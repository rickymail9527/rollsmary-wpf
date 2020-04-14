SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SUN_SetAgentProfileCancelHoldChipTran]
(
	/*
		版面: SC1.1.18 SetAgentProfileCancelHoldChipTran 凍結下線存款  (解凍)
		OP#30231 SunFinance 股東下線管理 API(個人化修改Phase2) 

		2019-06-24  @pMainCompNo 不用傳
		2019-06-30 22:00 加上Log到SpLog  ***s***
		2019-07-01 10:30 更改寫Log的方式  ***s***
		2019-07-09 加上FreezeUUID, UnFreezeUUID
		2019-07-10 18:14 加上UpdDataSource
		2019-08-02 去除取消功能，改為解凍
		2019-08-06 凍結sp改名  ***s***
	*/
	  @pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX) ,      
	  --@pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	  --@pNonceToken VARCHAR(64) = NULL,
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT

	/* --Example Call SP

		DECLARE @sNow AS DATETIME = [dbo].[fnUTC8Now]();
			DECLARE   @pErrCode INT = 0 ,
				   @pErrMsg NVARCHAR(200);
			exec  [apiSet].[SUN_SetAgentProfileCancelHoldChipTran]
				N'{
					"TestMode": "0",
					"NonceToken": "",
					"LastUpdDT": "2019-06-20 11:33:23.46"
				}',
			   N'{
					"RowID": 10000000010003
				}',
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
			@sUpdateJson NVARCHAR(MAX);

	SET @sBeginTranCount = @@trancount;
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

        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #sDataSet_SunSetAgentProfileHoldChipTran
        FROM    
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT,RecordState VARCHAR(1),LoginAgentCodeIn VARCHAR(14));        

		BEGIN TRY

		IF EXISTS(SELECT 1 
				  FROM #sDataSet_SunSetAgentProfileHoldChipTran ds 
				  LEFT JOIN dbo.AgentProfileHoldChipTran aphc WITH(NOLOCK) ON aphc.RowID = ds.RowID
				  WHERE aphc.RowID IS NULL OR
						aphc.RecStatus ='T' OR 
						aphc.HoldStatus <> 'O')
		BEGIN
			SET @pErrMsg = N'Record not Exists or holdStatus is completed or canceled so cannot be canceled';
        END

		---2019-06-20看需要再修改相應的@pJson Value處理 &  API特別的Check
		--- 通用的Check已經加在SetProcess, 以方便其他地方(React頁面/其他頁面/API)用
		IF ISNULL(@pErrMsg,'') <> '' 
		BEGIN
			SET @pErrCode = 100002
		END
		ELSE
        BEGIN
																				              
			IF @sBeginTranCount = 0
			BEGIN
				BEGIN TRAN;
			END;

			--2019-08-02,OP#31889,自動生成凍結存款單
		   SELECT @pBaseJson = (
					SELECT TestMode =  @sTestMode,
						    NonceToken = @sNonceToken,
							LastUpdDT = @sLastUpdDT,
					        UpdDataSource ='APPS_SC_SET_AG_HOLD_CHIP_TRAN'
						FOR JSON PATH
				) ; 
		   SELECT @sUpdateJson = (
		     SELECT d.RowID,FreezeType = 'U',d.LoginAgentCodeIn 
			 FROM #sDataSet_SunSetAgentProfileHoldChipTran d 
			 FOR JSON PATH
		   )
		   EXEC [spa].[SetProcessAgentProfileHoldChipTranFre] @pBaseJson = @pBaseJson,
														  @pJson = @sUpdateJson,                 -- nvarchar(max)
		                                                  @pMainCompNo = 10,    -- API 設置10
		                                                  @pReturnResultSet = @pReturnResultSet,       -- char(1)
		                                                  @pErrCode = @pErrCode OUTPUT, -- int
		                                                  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				
			--SELECT @sUpdateJson = (
			--	SELECT aphc.RowID,
			--			aphc.CrtTimestamp,
			--			aphc.AgentCodeIn,
			--			aphc.RequestRefNo,
			--			aphc.HoldType,
			--			aphc.ExpiryType,
			--			aphc.ExpiryDate,
			--			aphc.CurrCode,
			--			aphc.HoldChipAmt,
			--			aphc.FreezeUUID,
			--			aphc.UnFreezeUUID,
			--			aphc.ConfirmBy,
			--			aphc.ConfirmCompNo,
			--			'C' AS HoldStatus,
			--			aphc.RecStatus,
			--			@sLastUpdDT AS UpdDT,
			--			'U' AS RecordState
			--	FROM #sDataSet_SunSetAgentProfileHoldChipTran ds
			--	INNER JOIN dbo.AgentProfileHoldChipTran aphc ON aphc.RowID = ds.RowID
			--	FOR JSON PATH  
			--);

			----2019-07-10 18:14 加上UpdDataSource
			--SELECT @pBaseJson = (
			--		SELECT TestMode =  @sTestMode,
			--			    NonceToken = @sNonceToken,
			--				LastUpdDT = @sLastUpdDT,
			--		        UpdDataSource ='APPS_SC_SET_AG_CANCEL_HOLD_CHIP_TRAN'
			--			FOR JSON PATH
			--	) ; 

			--EXEC spa.SetProcessAgentProfileHoldChipTran   @pBaseJson = @pBaseJson,
			--												@pJson = @sUpdateJson,                 -- nvarchar(max)
			--												@pMainCompNo = 10,    -- API 設置10
			--												@pReturnResultSet = 'N',       -- char(1)
			--												@pErrCode = @pErrCode OUTPUT, -- int
			--												@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		END

			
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

		 IF OBJECT_ID('tempdb..#sBaseDataSet_SUNAgentProfileHoldChipTran') IS NOT NULL
            DROP TABLE #sBaseDataSet_SUNAgentProfileHoldChipTran;
		 IF OBJECT_ID('tempdb..#sDataSet_SunSetAgentProfileHoldChipTran') IS NOT NULL
            DROP TABLE #sDataSet_SunSetAgentProfileHoldChipTran;   
END
GO
