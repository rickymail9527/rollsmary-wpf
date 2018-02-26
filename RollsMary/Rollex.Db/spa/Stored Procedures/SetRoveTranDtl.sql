
CREATE PROCEDURE [spa].[SetRoveTranDtl]
    (
	 @pXML XML,
	 @pMainCompNo INT,
	 @pTranNo BIGINT,
	 @pUpdBy BIGINT,
	 @pErrCode INT = 0 OUTPUT,
	 @pErrMsg NVARCHAR(200) OUTPUT,
	 @pRtnTable CHAR(1) = 'Y'
    )
AS
    BEGIN
	/*
		版面：戶口 > 巨額報表管理
	*/
	   SET NOCOUNT ON;
	   DECLARE
		  @sThisTableName VARCHAR(50) = 'eRoveTranDtl', -- For RowID
		  @sBeginTranCount INT = 0,
		  @sRecCount INT = 0,
		  @sRuningIndex INT = 1,
		  @sRowID BIGINT = 0,
		  @sDocHandle INT,
		  @sLoopStart INT = 1,
		  @sUpdDt DATETIME2 = dbo.fnUTC8Now();
	        
	   DECLARE @sReturnRowID TABLE ( RowID BIGINT );
        --SELECT
        --    *
        --FROM
        --    @sReturnRowID;

	   DECLARE @sNow DATETIME2(7);
	   DECLARE @sUpdBy BIGINT;

	   SET @sNow = dbo.fnUTC8Now();

	   SET @sBeginTranCount = @@trancount;
	   SELECT
		  @pErrCode = 0,
		  @pErrMsg = '';
	    
	   EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

	   SELECT
		  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
		  *
	   INTO
		  #sDataSet_SetRoveTranDtl
	   FROM
		  OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wCompNo INT, wAgentCodeIn VARCHAR(14), wCustomerRid BIGINT, wTranNo VARCHAR(14), wTranType VARCHAR(5), 
			wTenderType VARCHAR(10), wType VARCHAR(10), wAmount NUMERIC, wBankConc VARCHAR(10), wTicketRefNo VARCHAR(30), 
			wRelName NVARCHAR(30), wFundTransfer CHAR(1), wRefTable VARCHAR(50), wRefRIDs VARCHAR(100), wCurDateTime DATETIME2, 
			wUpdBy BIGINT, wUpdDt DATETIME2, wAuthBy BIGINT, wIsVoid CHAR(1), RecordState VARCHAR(1)
		);
        					    
	   BEGIN TRY
	
		  IF @sBeginTranCount = 0
			 BEGIN
				BEGIN TRAN;
			 END;
				        
		  SET @sLoopStart = 1;
		  WHILE ( @sLoopStart <= (
							  SELECT
								COUNT(*)
							  FROM
								#sDataSet_SetRoveTranDtl
							) )
			 BEGIN

				IF (
					SELECT
					   RecordState
					FROM
					   #sDataSet_SetRoveTranDtl
					WHERE
					   wRowNum = @sLoopStart
				   ) = 'I'
				    BEGIN                           
					
					   EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
					   
					   UPDATE
						  #sDataSet_SetRoveTranDtl
					   SET
						  RowID = @sRowID,
						  wTranNo = @pTranNo,
						  wCurDateTime = @sNow,
						  wUpdDt = @sNow
					   FROM
						  #sDataSet_SetRoveTranDtl AS sdssrtd
					   WHERE
						  wRowNum = @sLoopStart; 			
				
					   INSERT	 INTO [dbo].[eRoveTranDtl]
							 ( RowID,
							   wCompNo,
							   wAgentCodeIn,
							   wCustomerRid,
							   wTranNo,
							   wTranType,
							   wTenderType,
							   wType,
							   wAmount,
							   wBankConc,
							   wTicketRefNo,
							   wRelName,
							   wFundTransfer,
							   wRefTable,
							   wRefRIDs,
							   wCurDateTime,
							   wUpdBy,
							   wUpdDt,
							   wAuthBy,
							   wIsVoid )
							 SELECT
								RowID,
								wCompNo,
								wAgentCodeIn,
								wCustomerRid,
								wTranNo,
								wTranType,
								wTenderType,
								wType,
								wAmount,
								wBankConc,
								wTicketRefNo,
								wRelName,
								wFundTransfer,
								wRefTable,
								wRefRIDs,
								wCurDateTime,
								wUpdBy,
								wUpdDt,
								wAuthBy = NULL,
								wIsVoid
							 FROM
								#sDataSet_SetRoveTranDtl cwlt
							 WHERE
								wRowNum = @sLoopStart;

				    END;
				ELSE
				    IF (
					    SELECT
						  RecordState
					    FROM
						  #sDataSet_SetRoveTranDtl
					    WHERE
						  wRowNum = @sLoopStart
					  ) = 'U'
					   BEGIN
       				
						  UPDATE
							 ertd
						  SET
							 wCompNo = tmp.wCompNo,
							 wAgentCodeIn = tmp.wAgentCodeIn,
							 wCustomerRid = tmp.wCustomerRid,
							 wTranNo = tmp.wTranNo,
							 wTranType = tmp.wTranType,
							 wTenderType = tmp.wTenderType,
							 wType = tmp.wType,
							 wAmount = tmp.wAmount,
							 wBankConc = tmp.wBankConc,
							 wTicketRefNo = tmp.wTicketRefNo,
							 wRelName = tmp.wRelName,
							 wFundTransfer = tmp.wFundTransfer,
							 wRefTable = tmp.wRefTable,
							 wRefRIDs = tmp.wRefRIDs,
							 wUpdBy = @pUpdBy,
							 wUpdDt = @sNow,
							 wAuthBy = tmp.wAuthBy,
							 wIsVoid = tmp.wIsVoid
						  FROM
							 [dbo].[eRoveTranDtl] ertd
							 INNER JOIN #sDataSet_SetRoveTranDtl tmp
							 ON ertd.RowID = tmp.RowID
						  WHERE
							 tmp.wRowNum = @sLoopStart;


					   END;
				    ELSE
					   IF (
						   SELECT
							 RecordState
						   FROM
							 #sDataSet_SetRoveTranDtl
						   WHERE
							 wRowNum = @sLoopStart
						 ) = 'D'
						  BEGIN

							 UPDATE
								[dbo].[eRoveTranDtl]
							 SET	
								wIsVoid = 'Y'
							 FROM
								[dbo].[eRoveTranDtl] ct
								INNER JOIN #sDataSet_SetRoveTranDtl tmp
								ON ct.RowID = tmp.RowID
							 WHERE
								tmp.wRowNum = @sLoopStart;

						  END;

				SET @sLoopStart = @sLoopStart + 1;
	
			 END;

			-- Return RowID affected
		  IF ( @pRtnTable = 'Y' )
			 BEGIN
				SELECT
				    RowID = RowID
				FROM
				    #sDataSet_SetRoveTranDtl;
			 END;
	
		  IF @sBeginTranCount = 0
			 AND @@trancount > 0
			 BEGIN
				COMMIT;
			 END;
			
	   END TRY
	   BEGIN CATCH
		  DECLARE
			 @sErrorNum INT,
			 @sCatchErrorMessage NVARCHAR(4000),
			 @xstate INT,
			 @sProcedureName VARCHAR(100),
			 @sRtnCodeLog INT,
			 @sErrMessageLog NVARCHAR(4000);
	        
		  SELECT
			 @sErrorNum = ERROR_NUMBER(),
			 @sCatchErrorMessage = ERROR_MESSAGE(),
			 @xstate = XACT_STATE(),
			 @sProcedureName = OBJECT_NAME(@@PROCID);
			
		  IF ISNULL(@pErrCode, 0) = 0
			 BEGIN
				SET @pErrCode = 999;
			 END;
		  SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
		  IF @sBeginTranCount = 0
			 AND ( @xstate = 1
				  OR @xstate = -1 )
			 BEGIN
				-- transaction created within this sp
				ROLLBACK;
			 END;
	        
	        -- Write Log
		  EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
	   END CATCH;
	
	   EXEC sp_xml_removedocument @sDocHandle;
    END;