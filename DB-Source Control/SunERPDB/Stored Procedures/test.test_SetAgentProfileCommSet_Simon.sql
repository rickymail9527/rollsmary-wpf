SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[test_SetAgentProfileCommSet_Simon]
    (
	/*
	用於Table AgentProfileCommSet的通用SET, 不處理任何的Logic, Check的Logic的放到spa.SetProcessAgentProfileCommSet
	版面: OP#30231 個人化Phase2 佣金設定的Set 
	2019-06-20 Create
	2019-06-30 增加 UpdDataSource , UpdDataAction , UpdUUID,

	DECLARE @sNow AS DATETIME = [dbo].[fnUTC8Now]();
	DECLARE   @pErrCode INT = 0 ,
	@pErrMsg NVARCHAR(200);
	EXEC  [spa].[SetAgentProfileCommSet] 
	N'{
	    "TestMode": "0",
		"NonceToken": "",
		"LastUpdDT": "2019-06-20 11:33:23.46"
	  }',
	N'{
		"RowID": 0,
		"CrtTimestamp": "2019-06-20 11:33:23.467",
		"AgentCodeIn": "1000010180",
		"ProfileTranType": "D",
		"BaseLevel": 0,
		"UseAdvanced": "Y",
		"LocationGrp": "mac01",
		"CompNo": 0,
		"CageCodeIn": "",
		"CageYear": "2019",
		"CageMonth": "06",
		"CurrCode": "",
		"RollTypeGroup": "",
		"CommRate": 0,
		"HavePoint": "",
		"RecStatus": "A",
		"UpdDataSource":"Demo",
		"UpdDataAction":1,
		"UpdUUID":"30003",
		"UpdBy": 0,
		"UpdDT": "2019-06-20 11:33:23.467",
	   "RecordState":"I"}'
		,0,'Y',@pErrCode OUTPUT, @pErrMsg OUTPUT
	SELECT @sNow,@pErrCode AS pErrCode, @pErrMsg AS ErrMsg 
	SELECT * FROM dbo.AgentProfileCommSet WHERE UpdDT >= @sNow
	SELECT * FROM dbo.AgentProfileCommSetHist WHERE UpdDT >= @sNow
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

        DECLARE @sThisTableName VARCHAR(50) = 'AgentProfileCommSet' ,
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
		INTO #sBaseDataSet_AgentProfileCommSet
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_AgentProfileCommSet ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_AgentProfileCommSet ds
		END
		---------- END Base Param------------------------------------    
    
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
                *
        INTO    #sDataSet_SetAgentProfileCommSet
        FROM    
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), BaseLevel INT, UseAdvanced VARCHAR(1), 
		 LocationGrp VARCHAR(15), CompNo INT, CageCodeIn VARCHAR(14), CageYear VARCHAR(4), CageMonth VARCHAR(4), CurrCode VARCHAR(3), 
		 RollTypeGroup VARCHAR(10), CommRate NUMERIC, HavePoint VARCHAR(1), RecStatus CHAR(1), 
		 UpdDataSource VARCHAR(20), UpdDataAction INT, UpdUUID VARCHAR(30), 
		 UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1));        
        BEGIN TRY	 

            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
        	          		          			-- Log Json SP Param  ***s***
			DECLARE  @sSpName1 VARCHAR(100) = OBJECT_NAME(@@PROCID) + '_2'
			EXEC spa.WriteJsonSpLog   @sSpName1 ,   @pBaseJson, @pJson,  @pErrCode,  @pErrMsg  -- ErrMsg Only Log,不會 OUTPUT
				
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetAgentProfileCommSet
						WHERE   RecordState = 'I' )
                BEGIN
					-- Set RowID by Sequence
					UPDATE #sDataSet_SetAgentProfileCommSet
					SET RowID = 0 WHERE RecordState = 'I';

					SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetAgentProfileCommSet

            SELECT * FROM dbo.AgentProfileSet aps

					WHILE @sCurrIndex <= @sRecCount BEGIN
						 IF EXISTS ( SELECT 1 FROM #sDataSet_SetAgentProfileCommSet
									 WHERE RecordState = 'I' AND RowNum = @sCurrIndex)
							BEGIN
								EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
								UPDATE #sDataSet_SetAgentProfileCommSet
								SET RowID = @sRowID WHERE RowNum = @sCurrIndex
							END
						SET @sCurrIndex = @sCurrIndex + 1;
					END	

                    INSERT  INTO [dbo].[AgentProfileCommSet]
                            ( RowID, CrtTimestamp, AgentCodeIn, ProfileTranType, BaseLevel, UseAdvanced, LocationGrp, CompNo, CageCodeIn, CageYear, CageMonth, CurrCode, RollTypeGroup, CommRate, HavePoint,
							 RecStatus, UpdDataSource, UpdDataAction, UpdUUID, UpdBy, UpdDT)
                            SELECT RowID, @sNow, AgentCodeIn1, ProfileTranType, BaseLevel, UseAdvanced, LocationGrp, CompNo, CageCodeIn, CageYear, CageMonth, CurrCode, RollTypeGroup, CommRate, HavePoint, 
							RecStatus, ISNULL(UpdDataSource,''), ISNULL(UpdDataAction,1), ISNULL(UpdUUID,''),UpdBy, @sNow FROM #sDataSet_SetAgentProfileCommSet
							WHERE   RecordState = 'I';
                END;
			
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetAgentProfileCommSet
						WHERE RecordState = 'U' )
                BEGIN
                    UPDATE apcs_t SET UpdDT = @sNow, AgentCodeIn = tmp.AgentCodeIn, ProfileTranType = tmp.ProfileTranType, BaseLevel = tmp.BaseLevel, UseAdvanced = tmp.UseAdvanced, LocationGrp = tmp.LocationGrp, CompNo = tmp.CompNo, CageCodeIn = tmp.CageCodeIn, CageYear = tmp.CageYear, CageMonth = tmp.CageMonth, CurrCode = tmp.CurrCode, RollTypeGroup = tmp.RollTypeGroup, CommRate = tmp.CommRate, HavePoint = tmp.HavePoint, 
					RecStatus = tmp.RecStatus,
					 UpdDataSource = ISNULL(tmp1.UpdDataSource,''), UpdDataAction = ISNULL(tmp.UpdDataAction,1), UpdUUID = ISNULL(tmp.UpdUUID,''),
					 UpdBy = tmp.UpdBy FROM [dbo].[AgentProfileCommSet] apcs_t INNER JOIN #sDataSet_SetAgentProfileCommSet tmp ON apcs_t.RowID = tmp.RowID					
                    WHERE tmp.RecordState = 'U';
                END;

            IF EXISTS ( SELECT  1
                        FROM #sDataSet_SetAgentProfileCommSet
						WHERE RecordState = 'D' )
                BEGIN			
                    --;THROW 70002, 'Deleted operation is not allowed', 1;
					UPDATE  apcs_t
                    SET     RecStatus = 'T' ,
                            UpdDT = @sNow
                    FROM    [dbo].[AgentProfileCommSet] apcs_t
                            INNER JOIN #sDataSet_SetAgentProfileCommSet tmp ON apcs_t.RowID = tmp.RowID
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
				FROM #sDataSet_SetAgentProfileCommSet;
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
			--SET @pErrCode = ERROR_NUMBER();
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
					-- Log Json SP Param  ***s***
					EXEC spa.WriteJsonSpLog   @sProcedureName,   @pBaseJson, @pJson,  @pErrCode,  @pErrMsg  -- ErrMsg Only Log,不會 OUTPUT    
				
                END;
            ELSE
                THROW;             			
                              
        END CATCH;

		IF @sTestMode = 999
		BEGIN
			 PRINT(@pJson);
		END
        						-- Log Json SP Param  ***s***
			DECLARE  @sSpName VARCHAR(100) = OBJECT_NAME(@@PROCID)
			EXEC spa.WriteJsonSpLog   @sSpName,   @pBaseJson, @pJson,  @pErrCode,  @pErrMsg  -- ErrMsg Only Log,不會 OUTPUT    
        IF OBJECT_ID('tempdb..#sDataSet_SetAgentProfileCommSet') IS NOT NULL
            DROP TABLE #sDataSet_SetAgentProfileCommSet;
		IF OBJECT_ID('tempdb..#sBaseDataSet_AgentProfileCommSet') IS NOT NULL
			DROP TABLE  #sBaseDataSet_AgentProfileCommSet;
    END;
GO
