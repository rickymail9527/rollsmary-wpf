SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiSet].[SUN_SetAgentProfileOverdueMarkerSet]
(
	 /*
	 版面:SC1.1.7 SetAgentProfileOverdueMarkerSet 儲存下線過期出碼通知 
	 OP#30231 SunFinance 股東下線管理 API(個人化修改Phase2) 

	 2019-06-19 修改XML爲JSON, 加上SetProcessAgentProfileOverdueMarkerSet處理Logic
	 2019-06-27 加check,股東才可以進行APP設定 
	 2019-06-30 22:00 加上Log到SpLog  ***s***
	 2019-07-01 10:30 更改寫Log的方式  ***s***
	 2019-07-03 16:30 更改OverIOUAmt字段定義，應該是OverIOUAmt(18,4)  
	 2019-07-05 16:00 OverIOUAmt保存時乘一萬  ***s***
	 2019-07-08 加上UpdDataSource
	 */
	 @pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
     @pJson NVARCHAR(MAX) , --AgentProfileOverdueMarkerSet Table相關Field的Json 
	 @pReturnResultSet CHAR(1) = 'N',
     @pErrCode INT = 0 OUTPUT ,
     @pErrMsg NVARCHAR(200) OUTPUT

/* --Example Call SP

	  DECLARE @sNow AS DATETIME = [dbo].[fnUTC8Now]();
	  DECLARE   @pErrCode INT = 0 ,
               @pErrMsg NVARCHAR(200);
		exec  [apiSet].[SUN_SetAgentProfileOverdueMarkerSet]
		  N'{
				"TestMode": "0",
				"NonceToken": "",
				"LastUpdDT": "2019-06-20 11:33:23.46"
			  }',
	       N'{"AgentCodeIn": "1000010180",
				"IsOverdueMarkerNotify": "Y",
				"IOUOverdueDay": 30,
				"OverIOUAmt": 123,
				"IsChipBNotify": "Y",
				"IsReturnIOUNotify": "Y",
				"IsCashInRolling": "Y"}',
	        'N',@pErrCode OUTPUT, @pErrMsg OUTPUT
      SELECT @pErrCode AS pErrCode, @pErrMsg AS pErrMsg 
	  SELECT * FROM dbo.AgentProfileOverdueMarkerSet WHERE UpdDT > @sNow
*/

)
AS
  BEGIN
        SET NOCOUNT ON;
        SET XACT_ABORT ON;
		SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
		DECLARE @sBeginTranCount	INT = 0 ,
				@sUpdateJson NVARCHAR(MAX);

		SET @sBeginTranCount = @@trancount;

		----------Base Param------------------------------------
		DECLARE 
			@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now()  -- For Checking Update is valid

		SELECT * 
		INTO #sBaseDataSet_SUNAgentProfileOverdueMarkerSet
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SUNAgentProfileOverdueMarkerSet ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_SUNAgentProfileOverdueMarkerSet ds
		END
		---------- END Base Param------------------------------------
		
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
                *
        INTO    #sDataSet_SunSetAgentProfileOverdueMarkerSet
		FROM OPENJSON(@pJson) WITH (
				RowID BIGINT,
				CrtTimestamp DATETIME2(7),
				AgentCodeIn VARCHAR(14),
				IsOverdueMarkerNotify VARCHAR(1),
				IOUOverdueDay INT,
				OverIOUAmt NUMERIC(18,4),
				IsChipBNotify VARCHAR(1),
				IsReturnIOUNotify VARCHAR(1),
				IsCashInRolling VARCHAR(1),
				RecStatus CHAR(1),
				UpdBy BIGINT,
				UpdDT DATETIME2(7),
				RecordState VARCHAR(1)
			);

		BEGIN TRY
				
		    ---2019-06-19看需要再修改相應的@pJson Value處理 &  API特別的Check
			--- 通用的Check已經加在SetProcess, 以方便其他地方(React頁面/其他頁面/API)用

			--股東才可以進行APP設定
			IF EXISTS(SELECT 1 FROM #sDataSet_SunSetAgentProfileOverdueMarkerSet ds WHERE  [dbo].[fnGetAgentIsShare](ds.AgentCodeIn,'N') = 'N')
			BEGIN
			    SET @pErrCode = 1000;
				SET @pErrMsg = N'不是股東,不能APP進行修改'
				RAISERROR(@pErrMsg,16,1);
			END

			--開啟才可以進行APP設定
			IF EXISTS(SELECT 1 FROM #sDataSet_SunSetAgentProfileOverdueMarkerSet ds WHERE [dbo].[fnGetIsAgentEnableAppsSettingOnAgentProfileSet](ds.AgentCodeIn,'N') = 'N')
			BEGIN
			    SET @pErrCode = 1000;
				SET @pErrMsg = N'該戶口沒有開啟APP設定'
				RAISERROR(@pErrMsg,16,1);
			END

			UPDATE ds
				SET RecordState = 'U', 
					RowID = apom.RowID, 
					UpdBy = 0,
					RecStatus = apom.RecStatus
			FROM #sDataSet_SunSetAgentProfileOverdueMarkerSet  ds
			INNER JOIN dbo.AgentProfileOverdueMarkerSet apom ON ds.AgentCodeIn = apom.AgentCodeIn AND apom.RecStatus = 'A'

			UPDATE ds
				SET RecordState = 'I', 
					RowID = 0,
					UpdBy = 0,
					RecStatus = 'A'
			FROM #sDataSet_SunSetAgentProfileOverdueMarkerSet  ds
			WHERE ds.RecordState IS NULL;

			--金額* 10000
            UPDATE ds
				SET OverIOUAmt = ISNULL(OverIOUAmt,0) * 10000
			FROM #sDataSet_SunSetAgentProfileOverdueMarkerSet  ds

			
			SELECT @sUpdateJson = (
				SELECT *  FROM #sDataSet_SunSetAgentProfileOverdueMarkerSet ds FOR JSON PATH  
			);
			--2019-07-08 加上UpdDataSource
			SELECT @pBaseJson = (
					SELECT TestMode =  @sTestMode,
						    NonceToken = @sNonceToken,
							LastUpdDT = @sLastUpdDT,
					        UpdDataSource ='APPS_SC_SET_AG_OVERDUE_MARKER_SET'
						FOR JSON PATH
				) ; 

			EXEC spa.SetProcessAgentProfileOverdueMarkerSet @pBaseJson = @pBaseJson,--@pBaseJson             -- nvarchar(max)
			                                    @pJson = @sUpdateJson,                 -- nvarchar(max)
			                                    @pMainCompNo = 10,             -- int
			                                    @pReturnResultSet = @pReturnResultSet,       -- char(1)
			                                    @pErrCode = @pErrCode OUTPUT, -- int
			                                    @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			/*
			EXEC spa.SetProcessAgentProfileOverdueMarkerSet @pJson = @sUpdateJson,                 -- nvarchar(max)
		                                                  @pMainCompNo = 10,    -- API 設置10
		                                                  @pTestMode = @pTestMode,               -- int
		                                                  @pNonceToken = '',            -- varchar(64)
		                                                  @pReturnResultSet = 'N',       -- char(1)
		                                                  @pErrCode = @pErrCode OUTPUT, -- int
		                                                  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		    */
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
				
		IF OBJECT_ID('tempdb..#sDataSet_SunSetAgentProfileOverdueMarkerSet') IS NOT NULL
           DROP TABLE #sDataSet_SunSetAgentProfileOverdueMarkerSet;  
		   
		IF OBJECT_ID('tempdb..#sBaseDataSet_SUNAgentProfileOverdueMarkerSet')  IS NOT NULL
			DROP TABLE  #sBaseDataSet_SUNAgentProfileOverdueMarkerSet;
     
    END;
GO
