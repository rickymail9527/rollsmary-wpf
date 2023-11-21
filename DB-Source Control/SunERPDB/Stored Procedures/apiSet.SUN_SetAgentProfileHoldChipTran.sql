SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[SUN_SetAgentProfileHoldChipTran]
(
	/*
		版面: SC1.1.17 SetAgentProfileHoldChipTran 儲存凍結下線存款
		OP#30231 SunFinance 股東下線管理 API(個人化修改Phase2) 

		2019-06-20 修改XML爲JSON, 加上SetProcessAgentProfileHoldChipTran處理Logic
		2019-06-27 修改精簡不需要傳的字段,加check,股東才可以進行APP設定
		2019-06-30 22:00 加上Log到SpLog  ***s***
		2019-07-01 10:30 更改寫Log的方式  ***s***
        2019-07-05 16:00 HoldChipAmt保存時乘一萬  ***s***
		2019-07-10 16:26 加上UpdDataSource
		2019-07-24 OP#31889,自動生成凍結存款單
		2019-08-04 09:53:36 HoldChipAmt保存時乘一萬  ***s***
		2019-08-06 15:20:00 凍結sp改名  ***s***
		2019-08-07 15:42 添加錯誤提示

	*/
	  @pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX) ,    
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT

/* --Example Call

	DECLARE @sNow AS DATETIME = [dbo].[fnUTC8Now]();
		DECLARE   @pErrCode INT = 0 ,
               @pErrMsg NVARCHAR(200);
		exec  [apiSet].[SUN_SetAgentProfileHoldChipTran]
			N'{"TestMode":"0","NonceToken":"","LastUpdDT":""}',
	       N'{"AgentCodeIn":"1000010182",
		   "HoldType":"CHIPB","ExpiryType":"LONGTERM",
		   "ExpiryDate":"2099-12-31","CurrCode":"HKD","HoldChipAmt":45.48,"LoginAgentCodeIn":"1000010180"}',
				'N',@pErrCode OUTPUT, @pErrMsg OUTPUT
      SELECT @pErrCode AS pErrCode, @pErrMsg AS pErrMsg 
	  SELECT * FROM dbo.AgentProfileHoldChipTran WHERE UpdDT > @sNow
 */
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
	DECLARE @sBeginTranCount INT = 0,	
			@sUpdateJson NVARCHAR(MAX),
			@sNow  DATETIME2 = dbo.fnUTC8Now();

	    SET @sBeginTranCount = @@trancount;

		CREATE TABLE #sDataSet_SunSetAgentProfileHoldChipTran_Result(
		    RowID BIGINT
		)

		----------Base Param------------------------------------
		DECLARE 
			@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now()  -- For Checking Update is valid

		SELECT * 
		INTO #sBaseDataSet_SUNAgentProfileHoldChipTran
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SUNAgentProfileHoldChipTran ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_SUNAgentProfileHoldChipTran ds
		END
		---------- END Base Param------------------------------------

        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
                *
        INTO    #sDataSet_SunSetAgentProfileHoldChipTran
        FROM    
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14),LoginAgentCodeIn VARCHAR(14), RequestRefNo VARCHAR(20), HoldType VARCHAR(20), ExpiryType VARCHAR(14), 
		 ExpiryDate DATE, CurrCode VARCHAR(3),HoldChipAmt NUMERIC(18,4), ConfirmBy BIGINT, ConfirmCompNo INT, HoldStatus CHAR(1), RecStatus CHAR(1),UpdDT DATETIME2(7), RecordState VARCHAR(1));        

		BEGIN TRY

		---2019-06-20看需要再修改相應的@pJson Value處理 &  API特別的Check
		--- 通用的Check已經加在SetProcess, 以方便其他地方(React頁面/其他頁面/API)用															              
		IF @sBeginTranCount = 0
				BEGIN
					BEGIN TRAN;
				END;
				
			--股東才可以進行APP設定
			IF EXISTS(SELECT 1 FROM #sDataSet_SunSetAgentProfileHoldChipTran ds WHERE  [dbo].[fnGetAgentIsShare](ds.AgentCodeIn,'Y') = 'N')
			BEGIN
			    SET @pErrCode = 1000;
				SET @pErrMsg = N'上線不是股東,不能APP進行修改'
				RAISERROR(@pErrMsg,16,1);
			END		

            --開啟才可以進行APP設定
			IF EXISTS(SELECT 1 FROM #sDataSet_SunSetAgentProfileHoldChipTran ds WHERE [dbo].[fnGetIsAgentEnableAppsSettingOnAgentProfileSet](ds.AgentCodeIn,'Y') = 'N')
			BEGIN
			    SET @pErrCode = 1000;
				SET @pErrMsg = N'該戶口上線沒有開啟APP設定'
				RAISERROR(@pErrMsg,16,1);
			END

			UPDATE ds
				SET RecordState = 'U', 
					RowID = apom.RowID, 
					--UpdBy = 0,
					RecStatus = apom.RecStatus
			FROM #sDataSet_SunSetAgentProfileHoldChipTran  ds
			INNER JOIN dbo.AgentProfileHoldChipTran apom ON ds.RowID = apom.RowID AND apom.RecStatus = 'A'

			UPDATE ds
				SET RecordState = 'I', 
					RowID = 0,
					--UpdBy = 0,
					RecStatus = 'A'
			FROM #sDataSet_SunSetAgentProfileHoldChipTran  ds
			WHERE ds.RecordState IS NULL;

			SELECT @sUpdateJson = (
				SELECT RowID = 0 , CrtTimestamp = @sNow, AgentCodeIn, RequestRefNo, HoldType, ExpiryType, 
		            ExpiryDate, CurrCode,
					ISNULL(HoldChipAmt,0) * 10000 AS HoldChipAmt, --2019-08-04 09:53:36 HoldChipAmt保存時乘一萬  ***s***
					ConfirmBy = 0, ConfirmCompNo= 0, HoldStatus = 'O',FreezeUUID = '', UnFreezeUUID = '', RecStatus= 'A',UpdDT = @sNow, RecordState 
		        FROM #sDataSet_SunSetAgentProfileHoldChipTran FOR JSON PATH  
			);
			--2019-07-10 16:26 加上UpdDataSource
			SELECT @pBaseJson = (
					SELECT TestMode =  @sTestMode,
						    NonceToken = @sNonceToken,
							LastUpdDT = @sLastUpdDT,
					        UpdDataSource ='APPS_SC_SET_AG_HOLD_CHIP_TRAN'
						FOR JSON PATH
				) ;

			INSERT INTO #sDataSet_SunSetAgentProfileHoldChipTran_Result(RowID)
			EXEC spa.SetProcessAgentProfileHoldChipTran   @pBaseJson = @pBaseJson,
														  @pJson = @sUpdateJson,                 -- nvarchar(max)
		                                                  @pMainCompNo = 10,    -- API 設置10
		                                                  @pReturnResultSet = 'Y',       -- char(1)
		                                                  @pErrCode = @pErrCode OUTPUT, -- int
		                                                  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
           --2019-08-07 15:42 添加錯誤提示
		   IF ISNULL(@pErrMsg,'') <> ''
				BEGIN
					RAISERROR(@pErrMsg,16,1);
				END

           --2019-07-24,OP#31889,自動生成凍結存款單
		   SELECT @sUpdateJson = (
		     SELECT r.RowID,FreezeType = 'F',d.LoginAgentCodeIn 
			 FROM #sDataSet_SunSetAgentProfileHoldChipTran_Result r
			 LEFT JOIN #sDataSet_SunSetAgentProfileHoldChipTran d ON 1=1
			 FOR JSON PATH
		   )
		   EXEC [spa].[SetProcessAgentProfileHoldChipTranFre] @pBaseJson = @pBaseJson,
														  @pJson = @sUpdateJson,                 -- nvarchar(max)
		                                                  @pMainCompNo = 10,    -- API 設置10
		                                                  @pReturnResultSet = @pReturnResultSet,       -- char(1)
		                                                  @pErrCode = @pErrCode OUTPUT, -- int
		                                                  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)


		   IF @sBeginTranCount = 0
				AND @@trancount > 0
				BEGIN
					IF @sTestMode = 1
						ROLLBACK;
					ELSE
						COMMIT;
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

		IF @sTestMode = 999
		BEGIN
			SELECT '#sBaseDataSet_SUNAgentProfileHoldChipTran',*  FROM #sBaseDataSet_SUNAgentProfileHoldChipTran
			SELECT '#sDataSet_SunSetAgentProfileHoldChipTran',*  FROM #sDataSet_SunSetAgentProfileHoldChipTran
		END

		 IF OBJECT_ID('tempdb..#sBaseDataSet_SUNAgentProfileHoldChipTran') IS NOT NULL
            DROP TABLE #sBaseDataSet_SUNAgentProfileHoldChipTran;
		 IF OBJECT_ID('tempdb..#sDataSet_SunSetAgentProfileHoldChipTran') IS NOT NULL
            DROP TABLE #sDataSet_SunSetAgentProfileHoldChipTran;   
		 IF OBJECT_ID('tempdb..#sDataSet_SunSetAgentProfileHoldChipTran_Result') IS NOT NULL
            DROP TABLE #sDataSet_SunSetAgentProfileHoldChipTran_Result;  
END
GO
