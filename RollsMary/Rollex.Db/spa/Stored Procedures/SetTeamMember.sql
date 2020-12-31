
	/****130- eIOUPenalty ****/
CREATE PROCEDURE [spa].[SetTeamMember]
    (
	 @pXML XML,
	 @pTeamRID BIGINT,
	 @pMainCompNo INT,
	 @pNonceToken VARCHAR(64),
	 @pErrCode INT = 0 OUTPUT,
	 @pErrMsg NVARCHAR(200) = '' OUTPUT
	
    )
AS
    BEGIN
	   SET NOCOUNT ON;

		
		--dbml
        --DECLARE @RtnResult AS TABLE
        --    (
        --      RowID BIGINT ,
        --      wTeamRID BIGINT ,
        --      wUsrRID BIGINT
        --    );
        --SELECT  *
        --FROM    @RtnResult;
        --RETURN;



	   DECLARE
		  @sThisTableName VARCHAR(50) = 'eTeamMembers', -- For RowID
		  @sBeginTranCount INT = 0,
		  @sRecCount INT = 0,
		  @sLoopStart INT = 1,
		  @sRowID BIGINT = 0,
		  @sDocHandle INT,
		  @sRecordStatus VARCHAR(1),
		  @sNow DATETIME2 = dbo.fnUTC8Now();
			
	        
	   DECLARE @sReturnRowID TABLE ( RowID BIGINT );
	        
	   SET @sBeginTranCount = @@trancount;
	   SELECT
		  @pErrCode = 0,
		  @pErrMsg = '';
	    
	   EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	    
	   SELECT
		  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
		  *
	   INTO
		  #sDataSet_SetTeamMember
	   FROM
		  OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
	    	RowID BIGINT,wTeamRID BIGINT,wUsrRID BIGINT, wCreateDt DATETIME2, wStatus VARCHAR(1), RecordState VARCHAR(1), wRole VARCHAR(10)
	    );

	   UPDATE
		  #sDataSet_SetTeamMember
	   SET
		  wTeamRID = @pTeamRID;

	   SELECT
		  @sRecCount = COUNT(*)
	   FROM
		  #sDataSet_SetTeamMember AS sdsstm;

    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
	   BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
		  IF @sBeginTranCount = 0
			 BEGIN
				BEGIN TRAN;
			 END;

		  SET @sLoopStart = 1;
		  WHILE ( @sLoopStart <= @sRecCount )
			 BEGIN

				SELECT
				    @sRecordStatus = RecordState
				FROM
				    #sDataSet_SetTeamMember AS sdsstm
				WHERE
				    wRowNum = @sLoopStart;
	        
				IF @sRecordStatus = 'I'
				    BEGIN
				-- Set RowID by Sequence
					   --UPDATE
						  --#sDataSet_SetTeamMember
					   --SET
						  --RowID = 0;

					   EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
					
					   UPDATE
						  #sDataSet_SetTeamMember
					   SET
						  RowID = @sRowID
					   WHERE
						  wRowNum = @sLoopStart;	        
				
					   INSERT	 INTO dbo.[eTeamMembers]
							 (
							   RowID,
							   wTeamRID,
							   wUsrRID,
							   wCreateDt,
							   wStatus,
							   wYearMth,
							   wOrgRID,
							   wRole
							 )
							 SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eIOUPenalty','','N','N','N','') to get below string
								RowID,
								wTeamRID,
								wUsrRID,
								@sNow,
								'A',
								'',
								RowID,
								wRole
							 FROM
								#sDataSet_SetTeamMember
							 WHERE
								wRowNum = @sLoopStart;
				    END;
				ELSE IF @sRecordStatus = 'U' BEGIN

					UPDATE etm SET 
						etm.wRole = t.wRole
					FROM
						#sDataSet_SetTeamMember t
					INNER JOIN dbo.eTeamMembers etm 
						ON t.RowID = etm.RowID

				END
				ELSE
				    IF @sRecordStatus = 'D'
					   BEGIN
						  UPDATE
							 dbo.eTeamMembers
						  SET
							 wStatus = 'T'
						  FROM
							 dbo.eTeamMembers AS etm
							 INNER JOIN #sDataSet_SetTeamMember AS sdsstm ON sdsstm.wUsrRID = etm.wUsrRID AND
																    sdsstm.wRowNum = @sLoopStart AND
																    sdsstm.wTeamRID = etm.wTeamRID
																	AND etm.RowID = sdsstm.RowID
							 
					   END;

				SET @sLoopStart = @sLoopStart + 1;

			 END;

		  IF @sBeginTranCount = 0 AND
			 @@trancount > 0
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
			
		  IF @sBeginTranCount = 0 AND
			 (
			   @xstate = 1 OR
			   @xstate = -1
			 )
			 BEGIN
				-- transaction created within this sp
				ROLLBACK;
			 END;
	        
	        -- Write Log
		  EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
	   END CATCH;
	
	   EXEC sp_xml_removedocument @sDocHandle;
    END;