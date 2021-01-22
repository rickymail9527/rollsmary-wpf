SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetAgentProfileBPlayRatio]
(
	/*
	  B仔佔成 保存
	  2019-07-10 增加 UpdDataSource , UpdDataAction , UpdUUID,RecKey

	 DECLARE   @pErrCode INT = 0 ,
	@pErrMsg NVARCHAR(200);
	EXEC  [spa].[SetAgentProfileBPlayRatio] 
	N'{
	    "TestMode": "0",
		"NonceToken": "",
		"LastUpdDT": "2019-06-20 11:33:23.46"
	  }',
	N'{
		"RowID": 0,
		"CrtTimestamp": "2019-06-20 15:10:01.393",
		"AgentCodeIn": "1000010180",
		"ProfileTranType": "D",
		"BaseLevel": 1,
		"UseAdvanced": "Y",
		"LocationGrp": "all",
		"CompNo": 0,
		"CageCodeIn": "",
		"CanBPlayMaxRatio": "Y",
		"RecStatus": "A",
		"RecKey": "4A97D113-0B36-44DD-9BFB-75A0DB9EC7EC",
		"UpdDataSource":"Demo",
		"UpdDataAction":1,
		"UpdUUID":"30003",
		"UpdBy": 0,
		"UpdDT": "2019-06-20 15:10:01.393",
		"RecordState":"I"}'
		,0,'Y',@pErrCode OUTPUT, @pErrMsg OUTPUT
	SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 
	*/
	  @pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX) ,    
	  @pMainCompNo INT,  	  
	  --@pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	  --@pNonceToken VARCHAR(64) = NULL,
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

        DECLARE @sThisTableName VARCHAR(50) = 'AgentProfileBPlayRatio' ,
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
		INTO #sBaseDataSet_SUNAgentProfileCommSet
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SUNAgentProfileCommSet ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_SUNAgentProfileCommSet ds
		END
		---------- END Base Param------------------------------------  
    
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
                *
        INTO    #sDataSet_SetAgentProfileBPlayRatio
        FROM    
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), BaseLevel INT, UseAdvanced VARCHAR(1), 
		 LocationGrp VARCHAR(15), CompNo INT, CageCodeIn VARCHAR(14), CanBPlayMaxRatio VARCHAR(1), RecStatus CHAR(1), RecKey VARCHAR(36),
		 UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1));        
        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
        		
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetAgentProfileBPlayRatio
						WHERE   RecordState = 'I' )
                BEGIN
					-- Set RowID by Sequence
					UPDATE #sDataSet_SetAgentProfileBPlayRatio
					SET RowID = 0 WHERE RecordState = 'I';

					SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetAgentProfileBPlayRatio

					WHILE @sCurrIndex <= @sRecCount BEGIN
						 IF EXISTS ( SELECT 1 FROM #sDataSet_SetAgentProfileBPlayRatio
									 WHERE RecordState = 'I' AND RowNum = @sCurrIndex)
							BEGIN
								EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
								UPDATE #sDataSet_SetAgentProfileBPlayRatio
								SET RowID = @sRowID WHERE RowNum = @sCurrIndex
							END
						SET @sCurrIndex = @sCurrIndex + 1;
					END	

                    INSERT  INTO [dbo].[AgentProfileBPlayRatio]
                            ( RowID, CrtTimestamp, AgentCodeIn, ProfileTranType, BaseLevel, UseAdvanced, LocationGrp, CompNo, CageCodeIn, CanBPlayMaxRatio, RecStatus,RecKey, UpdDataSource, UpdDataAction, UpdUUID, UpdBy, UpdDT)
                            SELECT RowID, @sNow, AgentCodeIn, ProfileTranType, BaseLevel, UseAdvanced, LocationGrp, CompNo, CageCodeIn, CanBPlayMaxRatio, RecStatus,
							ISNULL(RecKey,''), ISNULL(UpdDataSource,''), ISNULL(UpdDataAction,1), ISNULL(UpdUUID,''), UpdBy, @sNow FROM #sDataSet_SetAgentProfileBPlayRatio
							WHERE   RecordState = 'I';
                END;
			
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetAgentProfileBPlayRatio
						WHERE RecordState = 'U' )
                BEGIN
                    UPDATE apbpr_t SET UpdDT = @sNow, AgentCodeIn = tmp.AgentCodeIn, ProfileTranType = tmp.ProfileTranType, BaseLevel = tmp.BaseLevel, UseAdvanced = tmp.UseAdvanced, LocationGrp = tmp.LocationGrp, CompNo = tmp.CompNo, CageCodeIn = tmp.CageCodeIn, CanBPlayMaxRatio = tmp.CanBPlayMaxRatio, RecStatus = tmp.RecStatus,
					 UpdDataSource = ISNULL(tmp.UpdDataSource,''), UpdDataAction = ISNULL(tmp.UpdDataAction,1), UpdUUID = ISNULL(tmp.UpdUUID,''), UpdBy = tmp.UpdBy FROM [dbo].[AgentProfileBPlayRatio] apbpr_t INNER JOIN #sDataSet_SetAgentProfileBPlayRatio tmp ON apbpr_t.RowID = tmp.RowID					
                    WHERE tmp.RecordState = 'U';
                END;

            IF EXISTS ( SELECT  1
                        FROM #sDataSet_SetAgentProfileBPlayRatio
						WHERE RecordState = 'D' )
                BEGIN			
                    --;THROW 70002, 'Deleted operation is not allowed', 1;
					UPDATE  apbpr_t
                    SET     RecStatus = 'T' ,
                            UpdDT = @sNow
                    FROM    [dbo].[AgentProfileBPlayRatio] apbpr_t
                            INNER JOIN #sDataSet_SetAgentProfileBPlayRatio tmp ON apbpr_t.RowID = tmp.RowID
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
				FROM #sDataSet_SetAgentProfileBPlayRatio;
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
        
        IF OBJECT_ID('tempdb..#sDataSet_SetAgentProfileBPlayRatio') IS NOT NULL
            DROP TABLE #sDataSet_SetAgentProfileBPlayRatio;
    END


GO
