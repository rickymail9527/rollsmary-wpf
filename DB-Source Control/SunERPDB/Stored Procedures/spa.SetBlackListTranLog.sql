SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetBlackListTranLog]
    (
	--2020-05-19 OP#38593,IDNo VARCHAR(30) ->  IDNo VARCHAR(100)
	  @pBaseJson NVARCHAR(MAX),--TestMode, NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX) ,    
	  @pMainCompNo INT,  	  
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

        DECLARE @sThisTableName VARCHAR(50) = 'BlackListTranLog' ,
            @sBeginTranCount	INT = 0 ,          
            @sRecCount			INT = 0,
	        @sCurrIndex		INT = 1,
			@sRowID				BIGINT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now();
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
        
	    ----------Base Param------------------------------------
		DECLARE 
			@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now()  -- For Checking Update is valid

		SELECT * 
		INTO #sBaseDataSet_BlackListTranLog
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_BlackListTranLog ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_BlackListTranLog ds
		END
		---------- END Base Param------------------------------------
    
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
                *
        INTO    #sDataSet_SetBlackListTranLog
        FROM    
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT, CrtTimestamp DATETIME2(7), CompNo INT, CageCodeIn VARCHAR(14), AgentCodeIn VARCHAR(14), LogType VARCHAR(15), CustFromDB VARCHAR(15), CustomerRID BIGINT, BlackListRID BIGINT, BlackListType VARCHAR(10), LogTransferType VARCHAR(20), LogFinancialTranType VARCHAR(20), LogActionType VARCHAR(20), LogTranType VARCHAR(10), UUID VARCHAR(30), TranNo VARCHAR(15), LogCondition VARCHAR(30), AgentCName NVARCHAR(30), AgentEName NVARCHAR(40), AgentIDType VARCHAR(10), AgentIDNo VARCHAR(100), AgentBirthDate DATE, CustCName NVARCHAR(30), CustEName NVARCHAR(40), CustIDType VARCHAR(10), CustIDNo VARCHAR(100), CustBirthDate DATE, BlackListName NVARCHAR(50), BlackListTransliterate NVARCHAR(50), BlackListNationality VARCHAR(3), BlackListIDTypeName NVARCHAR(30), BlackListIDNo VARCHAR(100), BlackListBirthDate DATE, AuthBy BIGINT, UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1));        
        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
        		
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetBlackListTranLog
						WHERE   RecordState = 'I' )
                BEGIN
					-- Set RowID by Sequence
					UPDATE #sDataSet_SetBlackListTranLog
					SET RowID = 0 WHERE RecordState = 'I';

					SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetBlackListTranLog

					WHILE @sCurrIndex <= @sRecCount BEGIN
						 IF EXISTS ( SELECT 1 FROM #sDataSet_SetBlackListTranLog
									 WHERE RecordState = 'I' AND RowNum = @sCurrIndex)
							BEGIN
								EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
								UPDATE #sDataSet_SetBlackListTranLog
								SET RowID = @sRowID WHERE RowNum = @sCurrIndex
							END
						SET @sCurrIndex = @sCurrIndex + 1;
					END	

                    INSERT  INTO [dbo].[BlackListTranLog]
                            ( RowID, CrtTimestamp, CompNo, CageCodeIn, AgentCodeIn, LogType, CustFromDB, CustomerRID, BlackListRID, BlackListType, LogTransferType, LogFinancialTranType, LogActionType, LogTranType, UUID, TranNo, LogCondition, AgentCName, AgentEName, AgentIDType, AgentIDNo, AgentBirthDate, CustCName, CustEName, CustIDType, CustIDNo, CustBirthDate, BlackListName, BlackListTransliterate, BlackListNationality, BlackListIDTypeName, BlackListIDNo, BlackListBirthDate, AuthBy, UpdBy, UpdDT)
                            SELECT RowID, @sNow, CompNo, CageCodeIn, AgentCodeIn, LogType, CustFromDB, CustomerRID, BlackListRID, BlackListType, LogTransferType, LogFinancialTranType, LogActionType, LogTranType, UUID, TranNo, LogCondition, AgentCName, AgentEName, AgentIDType, AgentIDNo, AgentBirthDate, CustCName, CustEName, CustIDType, CustIDNo, CustBirthDate, BlackListName, BlackListTransliterate, BlackListNationality, BlackListIDTypeName, BlackListIDNo, BlackListBirthDate, AuthBy, UpdBy, @sNow FROM #sDataSet_SetBlackListTranLog
							WHERE   RecordState = 'I';
                END;
			
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetBlackListTranLog
						WHERE RecordState = 'U' )
                BEGIN
                    UPDATE bltl_t SET UpdDT = @sNow, CompNo = tmp.CompNo, CageCodeIn = tmp.CageCodeIn, AgentCodeIn = tmp.AgentCodeIn, LogType = tmp.LogType, CustFromDB = tmp.CustFromDB, CustomerRID = tmp.CustomerRID, BlackListRID = tmp.BlackListRID, BlackListType = tmp.BlackListType, LogTransferType = tmp.LogTransferType, LogFinancialTranType = tmp.LogFinancialTranType, LogActionType = tmp.LogActionType, LogTranType = tmp.LogTranType, UUID = tmp.UUID, TranNo = tmp.TranNo, LogCondition = tmp.LogCondition, AgentCName = tmp.AgentCName, AgentEName = tmp.AgentEName, AgentIDType = tmp.AgentIDType, AgentIDNo = tmp.AgentIDNo, AgentBirthDate = tmp.AgentBirthDate, CustCName = tmp.CustCName, CustEName = tmp.CustEName, CustIDType = tmp.CustIDType, CustIDNo = tmp.CustIDNo, CustBirthDate = tmp.CustBirthDate, BlackListName = tmp.BlackListName, BlackListTransliterate = tmp.BlackListTransliterate, BlackListNationality = tmp.BlackListNationality, BlackListIDTypeName = tmp.BlackListIDTypeName, BlackListIDNo = tmp.BlackListIDNo, BlackListBirthDate = tmp.BlackListBirthDate, AuthBy = tmp.AuthBy, UpdBy = tmp.UpdBy FROM [dbo].[BlackListTranLog] bltl_t INNER JOIN #sDataSet_SetBlackListTranLog tmp ON bltl_t.RowID = tmp.RowID					
                    WHERE tmp.RecordState = 'U';
                END;

            IF EXISTS ( SELECT  1
                        FROM #sDataSet_SetBlackListTranLog
						WHERE RecordState = 'D' )
                BEGIN			
                    --;THROW 70002, 'Deleted operation is not allowed', 1;
					UPDATE  bltl_t
                    SET     RecStatus = 'T' ,
                            UpdDT = @sNow
                    FROM    [dbo].[BlackListTranLog] bltl_t
                            INNER JOIN #sDataSet_SetBlackListTranLog tmp ON bltl_t.RowID = tmp.RowID
                    WHERE   tmp.RecordState = 'D';
                END;          

           IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    IF @sTestMode = 1
						ROLLBACK;
					ELSE
						COMMIT;
                END;

			-- Return RowID List
			IF @pReturnResultSet = 'Y'
			BEGIN
				SELECT  RowID
				FROM #sDataSet_SetBlackListTranLog;
			END;
        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
        
            SET @sErrorNum = ERROR_NUMBER();
			SET @pErrCode = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 70001;
                END;

            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);

            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;

                    -- Write Log	
					 EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
				
                END;
            ELSE
                THROW;             			
                              
        END CATCH;
        
        IF OBJECT_ID('tempdb..#sDataSet_SetBlackListTranLog') IS NOT NULL
            DROP TABLE #sDataSet_SetBlackListTranLog;
    END;
GO
