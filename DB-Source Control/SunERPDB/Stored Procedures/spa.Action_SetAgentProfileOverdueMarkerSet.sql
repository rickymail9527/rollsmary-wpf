SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[Action_SetAgentProfileOverdueMarkerSet]
(
   /*
		版面: React - 儲存下線過期出碼通知 
		OP#30231 SunFinance 股東下線管理 API(個人化修改Phase2) 
		2019-06-30 22:00 加上Log到SpLog  ***s***
		2019-07-01 10:30 更改寫Log的方式  ***s***
		2019-07-03 17:00 更改NUMERIC類型字段定義，應該是NUMERIC(18,4)     ***s***
		2019-07-05 16:00 HoldChipAmt保存時乘一萬  ***s***
		2019-07-08 11:04加上UpdDataSource
		2019-07-11 11:33加上 股東可否可在APP進行修改
		2019-07-12 16:00 設置股東可否可在APP進行修改 改為 call SetProcessAgentProfileSetEnableAppsSetting
		2019-07-12 18:30 加上UpdDataSource &  UpdUUID

		*/
	 @pBaseJson NVARCHAR(MAX),
     @pJson NVARCHAR(MAX) , --AgentProfileOverdueMarkerSet Table相關Field的Json 
	 @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
     @pErrCode INT = 0 OUTPUT ,
     @pErrMsg NVARCHAR(200) OUTPUT

	 /*
		-------------------------------------------------------
		DECLARE @sNow AS DATETIME = [dbo].[fnUTC8Now]();
		DECLARE @pErrCode INT = 0,
			@pErrMsg NVARCHAR(200);

		EXEC [spa].[Action_SetAgentProfileOverdueMarkerSet] 
			N'{"TestMode": 0,
				"NonceToken": ""
				}',
			N'{"AgentCodeIn": "1000010181",
				"IsOverdueMarkerNotify": "Y",
				"IOUOverdueDay": 30,
				"OverIOUAmt": 20,
				"IsChipBNotify": "Y",
				"IsReturnIOUNotify": "Y",
				"IsCashInRolling": "Y",
				"EnableAppsSetting": "Y",
				"UpdBy":0}'	,
			0,
			@pErrCode OUTPUT,
			@pErrMsg OUTPUT

		SELECT @pErrCode AS pErrCode,
			@pErrMsg AS pErrMsg

		SELECT *
		FROM dbo.AgentProfileOverdueMarkerSet
		WHERE UpdDT > @sNow

	 */
)
AS
  BEGIN
        SET NOCOUNT ON;
        SET XACT_ABORT ON;
		SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
		DECLARE @sBeginTranCount	INT = 0 ,
				@sUpdateJson NVARCHAR(MAX),
				@sUpdUUID VARCHAR(30) = RollsMary.dbo.fnGetGuid(10,'APC');

		SET @sBeginTranCount = @@trancount;
		
				----------Base Param------------------------------------
		DECLARE 
			@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now()  -- For Checking Update is valid

		CREATE TABLE #sDataSet_ActionSetAgentProfileOverdueMarkerSet_AgentProfileSet(
			AgentCodeIn VARCHAR(14), 
			EnableAppsSetting VARCHAR(1), 
			UpdBy BIGINT, 
			RecordState VARCHAR(1)
		)

		SELECT * 
		INTO #sBaseDataSet_ActionSetAgentProfileOverdueMarkerSet
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_ActionSetAgentProfileOverdueMarkerSet ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_ActionSetAgentProfileOverdueMarkerSet ds
		END
		---------- END Base Param------------------------------------

        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #sDataSet_Action_SetAgentProfileOverdueMarkerSet
		FROM OPENJSON(@pJson) WITH (
				RowID BIGINT,
				--CrtTimestamp DATETIME2(7),
				AgentCodeIn VARCHAR(14),
				IsOverdueMarkerNotify VARCHAR(1),
				IOUOverdueDay INT,
				OverIOUAmt NUMERIC(18,4),
				IsChipBNotify VARCHAR(1),
				IsReturnIOUNotify VARCHAR(1),
				IsCashInRolling VARCHAR(1),
				EnableAppsSetting VARCHAR(1),
				RecStatus CHAR(1),
				UpdBy BIGINT,
				--UpdDT DATETIME2(7),
				RecordState VARCHAR(1)
			);

		BEGIN TRY	

			IF @sBeginTranCount = 0
			BEGIN
				BEGIN TRAN;
			END;

		    ---2019-06-19看需要再修改相應的@pJson Value處理 &  API特別的Check
			--- 通用的Check已經加在SetProcess, 以方便其他地方(React頁面/其他頁面/API)用

			UPDATE ds
				SET RecordState = 'U', 
					RowID = apom.RowID, 
					RecStatus = apom.RecStatus
			FROM #sDataSet_Action_SetAgentProfileOverdueMarkerSet  ds
			INNER JOIN dbo.AgentProfileOverdueMarkerSet apom ON ds.AgentCodeIn = apom.AgentCodeIn AND apom.RecStatus = 'A'

			UPDATE ds
				SET RecordState = 'I', 
					RowID = 0,
					RecStatus = 'A'
			FROM #sDataSet_Action_SetAgentProfileOverdueMarkerSet  ds
			WHERE ds.RecordState IS NULL;
			
			--金額* 10000
            UPDATE ds
				SET OverIOUAmt = ISNULL(OverIOUAmt,0) * 10000
			FROM #sDataSet_Action_SetAgentProfileOverdueMarkerSet  ds

			SELECT @sUpdateJson = (
				SELECT ds.RowID,
					   ds.AgentCodeIn,
					   ds.IsOverdueMarkerNotify,
					   ds.IOUOverdueDay,
					   ds.OverIOUAmt,
					   ds.IsChipBNotify,
					   ds.IsReturnIOUNotify,
					   ds.IsCashInRolling,
					   ds.RecStatus,
					   ds.UpdBy,
					   ds.RecordState
				FROM #sDataSet_Action_SetAgentProfileOverdueMarkerSet ds 
				FOR JSON PATH  
			);

			--2019-07-08 11:04加上UpdDataSource
			SELECT @pBaseJson = (
					SELECT TestMode =  @sTestMode,
						    NonceToken = @sNonceToken,
							LastUpdDT = @sLastUpdDT,
					        UpdDataSource ='MARY_ACTION_SETAGENTPROFILEOVERDUEMARKERSET',
							UpdUUID = @sUpdUUID
						FOR JSON PATH 
				) ; 

			EXEC spa.SetProcessAgentProfileOverdueMarkerSet @pBaseJson = @pBaseJson,             -- nvarchar(max)
			                                    @pJson = @sUpdateJson,                 -- nvarchar(max)
			                                    @pMainCompNo = 10,             -- int
			                                    @pReturnResultSet = 'N',       -- char(1)
			                                    @pErrCode = @pErrCode OUTPUT, -- int
			                                    @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			IF @pErrCode <> 0 BEGIN
				RAISERROR(@pErrMsg,16,1);
			END

			
			INSERT INTO #sDataSet_ActionSetAgentProfileOverdueMarkerSet_AgentProfileSet
			(
				AgentCodeIn,
				EnableAppsSetting,
				UpdBy,
				RecordState
			)
			SELECT ds.AgentCodeIn,
				   ds.EnableAppsSetting,
				   ds.UpdBy,
				   RecordState = IIF(aps.AgentCodeIn IS NOT NULL,'U','I')
			FROM #sDataSet_Action_SetAgentProfileOverdueMarkerSet ds
			LEFT JOIN dbo.AgentProfileSet aps ON aps.AgentCodeIn = ds.AgentCodeIn

			SELECT @sUpdateJson = (
				SELECT ds.AgentCodeIn,
					   ds.EnableAppsSetting,
					   ds.UpdBy,
					   ds.RecordState
				FROM #sDataSet_ActionSetAgentProfileOverdueMarkerSet_AgentProfileSet ds
				FOR JSON PATH  
			);

			EXEC spa.SetProcessAgentProfileSetEnableAppsSetting  @pBaseJson = @pBaseJson,             -- nvarchar(max)
			                                                     @pJson = @sUpdateJson,                 -- nvarchar(max)
																 @pMainCompNo = 10,             -- int
															     @pReturnResultSet = 'N',       -- char(1)
																 @pErrCode = @pErrCode OUTPUT, -- int
			                                                     @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			IF @pErrCode <> 0 BEGIN
				RAISERROR(@pErrMsg,16,1);
			END

			IF @sBeginTranCount = 0
				AND @@trancount > 0
			BEGIN
				IF @sTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
			END;	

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

		IF OBJECT_ID('tempdb..#sDataSet_ActionSetAgentProfileOverdueMarkerSet_AgentProfileSet') IS NOT NULL
           DROP TABLE #sDataSet_ActionSetAgentProfileOverdueMarkerSet_AgentProfileSet; 

		IF OBJECT_ID('tempdb..#sDataSet_Action_SetAgentProfileOverdueMarkerSet') IS NOT NULL
           DROP TABLE #sDataSet_Action_SetAgentProfileOverdueMarkerSet; 
		       
		IF OBJECT_ID('tempdb..#sBaseDataSet_ActionSetAgentProfileOverdueMarkerSet')  IS NOT NULL
			DROP TABLE  #sBaseDataSet_ActionSetAgentProfileOverdueMarkerSet; 
     
    END;
GO
