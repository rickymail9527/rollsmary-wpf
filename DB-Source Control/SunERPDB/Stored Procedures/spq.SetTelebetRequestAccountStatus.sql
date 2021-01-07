SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[SetTelebetRequestAccountStatus]
(
	/*
	 exec [spq].[SetTelebetRequestAccountStatus] N'<DataSet><Record RowID="99000000010002" ApprovedStatus="S" WorldCheckStatus="I" RecStatus="F" UpdBy="1" UpdDt="2018-11-15 10:00:00.000000" RecordState="U" /></DataSet>'
	 ,10,0,'','N',0,''
	*/
      @pXML XML ,      
	  @pMainCompNo INT ,
	  @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	  @pNonceToken VARCHAR(64) ,
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
)
AS 
BEGIN 
   SET NOCOUNT ON;
        SET XACT_ABORT ON;
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		----------result set-----------
		--DECLARE @sResultSet TABLE (
		--  RowID  BIGINT
		--)     
		--SELECT * FROM @sResultSet; RETURN
		---------end result set--------

		 DECLARE  @sThisTableName	VARCHAR(50) = 'TelebetRequestAccount', -- For RowID
            @sBeginTranCount	INT = 0 ,
            @sDocHandle			INT,
            @sRecCount			INT = 0,
	        @sCurrIndex		    INT = 1,
			@sRowID				BIGINT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now();
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';

		DECLARE @vDataSet_TemDataForSet TABLE(
			wRowNum  BIGINT IDENTITY(1, 1) PRIMARY KEY,
			RowID BIGINT, 
			[ApprovedStatus] VARCHAR(1),
			[WorldCheckStatus] VARCHAR(1),
			[RecStatus] VARCHAR(1),
			UpdBy BIGINT, 
			UpdDt DATETIME2, 
			RecordState VARCHAR(1)
		)
        
		INSERT INTO @vDataSet_TemDataForSet(
		    [RowID] , 
			[ApprovedStatus] ,
			[WorldCheckStatus] ,
			[RecStatus] ,
			UpdBy , 
			UpdDt , 
			RecordState 
		)
	    SELECT [RowID]          = T.tmp.value('@RowID',			'BIGINT'), 
			[ApprovedStatus]    = T.tmp.value('@ApprovedStatus','VARCHAR(1)'),
			[WorldCheckStatus]  = T.tmp.value('@WorldCheckStatus','VARCHAR(1)'),
			[RecStatus]         = T.tmp.value('@RecStatus',		'VARCHAR(1)'),
			UpdBy               = T.tmp.value('@UpdBy',			'BIGINT'), 
			UpdDt               = T.tmp.value('@UpdDt',			'DATETIME2'), 
			RecordState         = T.tmp.value('@RecordState',	'VARCHAR(1)')
	    FROM @pXML.nodes('/DataSet/Record') T (tmp)
		
		BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;	
			
            IF EXISTS ( SELECT  1
                        FROM    @vDataSet_TemDataForSet
						WHERE RecordState = 'U' )
                BEGIN

				  DECLARE 
			         @sApprovedStatus VARCHAR(1),
					 @sWorldCheckStatus VARCHAR(1),
					 @sRecStatus VARCHAR(1);

				  SELECT @sRecCount = COUNT(*) FROM @vDataSet_TemDataForSet
				  WHILE @sCurrIndex <= @sRecCount BEGIN
						 SELECT @sApprovedStatus = ApprovedStatus,
								@sWorldCheckStatus = WorldCheckStatus,@sRecStatus = RecStatus 
						 FROM @vDataSet_TemDataForSet 
						 WHERE wRowNum = @sCurrIndex;
						
						 IF @sApprovedStatus NOT IN ('I','S','F')
						 BEGIN
							 SET @pErrCode = 1001;
							 SET @pErrMsg = N'ApprovedStatus must be ''I'',''S'' OR ''F'''
							 RAISERROR(@pErrMsg,16,1);
						 END
						 IF @sWorldCheckStatus NOT IN ('I','S','F')
						 BEGIN
							 SET @pErrCode = 1001;
							 SET @pErrMsg = N'WorldCheckStatus must be ''I'',''S'' OR ''F'''
							 RAISERROR(@pErrMsg,16,1);
						 END
						 IF @sRecStatus NOT IN ('I','S','F')
						 BEGIN
							 SET @pErrCode = 1001;
							 SET @pErrMsg = N'RecStatus must be ''I'',''S'' OR ''F'''
							 RAISERROR(@pErrMsg,16,1);
						 END
						 SET @sCurrIndex = @sCurrIndex + 1;
					END	

                    UPDATE oth_t SET ApprovedStatus = tmp.ApprovedStatus, WorldCheckStatus = tmp.WorldCheckStatus, RecStatus = tmp.RecStatus, 
									 UpdBy = tmp.UpdBy, UpdDt = @sNow 
					FROM [dbo].[TelebetRequestAccount] oth_t 
					INNER JOIN @vDataSet_TemDataForSet tmp ON oth_t.RowID = tmp.RowID					
                    WHERE tmp.RecordState = 'U';
             END;

			-- Return RowID affected
			IF (@pReturnResultSet = 'Y')
		    BEGIN
				SELECT
	        		RowID
				FROM
	        		@vDataSet_TemDataForSet
	        END

	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	IF @pTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
	        END
			
	    END TRY
	    BEGIN CATCH
			DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
        
            SET  @sErrorNum = ERROR_NUMBER();
            SET	 @sCatchErrorMessage = ERROR_MESSAGE();
			SET	 @xstate = XACT_STATE();
            SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
                                  @sCatchErrorMessage);
            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;
		
                   -- Write Log
                    EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
	    END CATCH
END


GO
