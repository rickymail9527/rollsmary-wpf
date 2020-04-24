SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiSet].[SUN_SetAgentProfileSetEnableAppsSetting]
(
	 /*
	 OP#30231 SunFinance 股東下線管理 API(個人化修改Phase2) 
	 2019-07-11 create sp 股東是否可以在APP進行修改
	 */
	 @pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
     @pJson NVARCHAR(MAX) , --AgentProfileSet Table相關Field的Json 
	 @pReturnResultSet CHAR(1) = 'N',
     @pErrCode INT = 0 OUTPUT ,
     @pErrMsg NVARCHAR(200) OUTPUT

/* --Example Call SP

	  DECLARE @sNow AS DATETIME = [dbo].[fnUTC8Now]();
	  DECLARE   @pErrCode INT = 0 ,
               @pErrMsg NVARCHAR(200);
		exec  [apiSet].[SUN_SetAgentProfileSetEnableAppsSetting]
		  N'{
				"TestMode": "0",
				"NonceToken": "",
				"LastUpdDT": "2019-06-20 11:33:23.46"
			  }',
	       N'{"AgentCodeIn": "1000010181",
					"EnableAppsSetting": "Y",
					"UpdBy":"0"
					}',
	        'N',@pErrCode OUTPUT, @pErrMsg OUTPUT
      SELECT @pErrCode AS pErrCode, @pErrMsg AS pErrMsg 
	  SELECT * FROM dbo.AgentProfileSet WHERE UpdDT > @sNow
*/

)
AS
  BEGIN
        SET NOCOUNT ON;
        SET XACT_ABORT ON;
		SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
		DECLARE @sBeginTranCount	INT = 0 ,
				@sUpdateJson NVARCHAR(MAX),
	            @sUpdUUID VARCHAR(30) = RollsMary.dbo.fnGetGuid(10,'APC')

		SET @sBeginTranCount = @@trancount;


		----------Base Param------------------------------------
		DECLARE 
			@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now()  -- For Checking Update is valid

		SELECT * 
		INTO #sBaseDataSet_SUNAgentProfileSetEnableAppsSetting
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SUNAgentProfileSetEnableAppsSetting ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_SUNAgentProfileSetEnableAppsSetting ds
		END
		---------- END Base Param------------------------------------
		
        SELECT   
                *
        INTO    #sDataSet_SunSetAgentProfileSetEnableAppsSetting
		FROM OPENJSON(@pJson) WITH (
				AgentCodeIn VARCHAR(14), 
				EnableAppsSetting VARCHAR(1), 
				UpdBy BIGINT,
				UpdDT DATETIME,
				RecordState VARCHAR(1)
			);

		BEGIN TRY
				
			--- 通用的Check已經加在SetProcess, 以方便其他地方(React頁面/其他頁面/API)用

			--股東才可以進行APP設定
			IF EXISTS(SELECT 1 FROM #sDataSet_SunSetAgentProfileSetEnableAppsSetting ds WHERE  [dbo].[fnGetAgentIsShare](ds.AgentCodeIn,'N') = 'N')
			BEGIN
			    SET @pErrCode = 1000;
				SET @pErrMsg = N'不是股東,不能APP進行修改'
				RAISERROR(@pErrMsg,16,1);
			END

			--開啟才可以進行APP設定
			--IF EXISTS(SELECT 1 FROM #sDataSet_SunSetAgentProfileSetEnableAppsSetting ds WHERE [dbo].[fnGetIsAgentEnableAppsSettingOnAgentProfileSet](ds.AgentCodeIn,'N') = 'N')
			--BEGIN
			--    SET @pErrCode = 1000;
			--	SET @pErrMsg = N'該戶口沒有開啟APP設定'
			--	RAISERROR(@pErrMsg,16,1);
			--END

			UPDATE ds
				SET RecordState = 'U',
				UpdBy = 0
			FROM #sDataSet_SunSetAgentProfileSetEnableAppsSetting  ds
			INNER JOIN dbo.AgentProfileSet apcsv ON ds.AgentCodeIn = apcsv.AgentCodeIn 

					
			SELECT @sUpdateJson = (
				SELECT *  FROM #sDataSet_SunSetAgentProfileSetEnableAppsSetting ds FOR JSON PATH  
			);
			SELECT @pBaseJson = (
					SELECT TestMode =  @sTestMode,
						    NonceToken = @sNonceToken,
							LastUpdDT = @sLastUpdDT,
							UpdDataSource = 'APPS_SC_SET_AG_ENABLE_APPS_SETTING',
							UpdUUID = @sUpdUUID
						FOR JSON PATH
				) ; 

			EXEC spa.SetProcessAgentProfileSetEnableAppsSetting   @pBaseJson = @pBaseJson,--@pBaseJson             -- nvarchar(max)
															      @pJson = @sUpdateJson,                 -- nvarchar(max)
																  @pMainCompNo = 10,             -- int
															      @pReturnResultSet = @pReturnResultSet,       -- char(1)
			                                                      @pErrCode = @pErrCode OUTPUT, -- int
			                                                      @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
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
				    EXEC spa.WriteErrorLog 10, 10, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
					
                END;
            ELSE
                THROW;             			
                              
        END CATCH;  

	    --------Log Json SP Param  ***s***---------
		DECLARE  @sSpName VARCHAR(100) = OBJECT_NAME(@@PROCID)
		EXEC spa.WriteJsonSpLog @pSpName = @sSpName,    -- varchar(100)
		                        @pBaseJson = @pBaseJson, -- nvarchar(max)
		                        @pJson = @pJson,     -- nvarchar(max)
		                        @pLogErrCode = @pErrCode, -- Only Log,不會OUTPUT
		                        @pLogErrMsg = @pErrMsg    -- Only Log,不會 OUTPUT
        ---------END Log Json Sp Param-------------------------------
				
		IF OBJECT_ID('tempdb..#sDataSet_SunSetAgentProfileSetEnableAppsSetting') IS NOT NULL
           DROP TABLE #sDataSet_SunSetAgentProfileSetEnableAppsSetting;  
		   
		IF OBJECT_ID('tempdb..#sBaseDataSet_SUNAgentProfileSetEnableAppsSetting')  IS NOT NULL
			DROP TABLE  #sBaseDataSet_SUNAgentProfileSetEnableAppsSetting;
     
    END;
GO
