SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProcessAgentProfileSetEnableAppsSetting]
    (
	/*
	版面: OP#30231 個人化Phase2 股東是否可在APP進行修改
	 更新AgentProfileSet & 寫入Queue 
	 ([apiSet].[SUN_SetAgentProfileSetEnableAppsSetting] &  [spa].[Action_SetAgentProfileOverdueMarkerSet])

	2019-07-10 Create  ***s***
	2019-07-12 放在Queue 中處理的SP參數改為JSON格式
	DECLARE @sNow AS DATETIME = [dbo].[fnUTC8Now]();
	DECLARE   @pErrCode INT = 0 ,
				 @pErrMsg NVARCHAR(200);
		exec  [spa].[SetProcessAgentProfileSetEnableAppsSetting]
			N'{
					"TestMode": "999",
					"NonceToken": "",
					"LastUpdDT": "2019-06-20 11:33:23.46"
				}',
		    N'{
					"AgentCodeIn": "1000010183",
					"EnableAppsSetting": "N",
					"UpdBy":"0",
					"RecordState":"U"}',
			10,'Y',@pErrCode OUTPUT, @pErrMsg OUTPUT
		SELECT @pErrCode AS ErrCode, @pErrMsg AS ErrMsg
		SELECT * FROM dbo.AgentProfileSet WHERE UpdDT > @sNow

	*/
	  @pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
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

	DECLARE @sBeginTranCount INT = 0,	
			@sUpdateJson NVARCHAR(MAX),
			@sNow  DATETIME2 = dbo.fnUTC8Now(),
			@sRowId BIGINT,
			@sRecCount INT = 0,
			@sCurrIndex INT = 1;

    CREATE TABLE  #sDataSet_SunSetAgentProfileSetEnableAppsSetting 
	(
		 AgentCodeIn VARCHAR(14), 
		 EnableAppsSetting VARCHAR(1), 
		 UpdBy BIGINT,
		 UpdDT DATETIME,
		 RecordState VARCHAR(1)
	);

	CREATE TABLE  #sDataSet_SunSetAgentProfileSetEnableAppsSettingVersion 
	(
		 wRowNum BIGINT IDENTITY(1,1),
		 AgentCodeIn VARCHAR(14), 
		 EnableAppsSetting VARCHAR(1), 
		 UpdBy BIGINT,
		 UpdDT DATETIME,
		 RecordState VARCHAR(1)
	);

        
	SET @sBeginTranCount = @@trancount;

	----------Base Param------------------------------------
		DECLARE 
			@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now(),  -- For Checking Update is valid
			@sUpdDataSource VARCHAR(50),
			@sVersionJson NVARCHAR(max),
			@sUpdUUID VARCHAR(30)

		SELECT * 
		INTO #sBaseDataSet_SunSetAgentProfileSetEnableAppsSetting
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7),
			UpdDataSource VARCHAR(50),
			UpdUUID VARCHAR(30)
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SunSetAgentProfileSetEnableAppsSetting ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now()),
				@sUpdDataSource = ISNULL(ds.UpdDataSource,''),
				@sUpdUUID = ISNULL(ds.UpdUUID,'')
			FROM #sBaseDataSet_SunSetAgentProfileSetEnableAppsSetting ds
		END
		---------- END Base Param------------------------------------

		INSERT INTO #sDataSet_SunSetAgentProfileSetEnableAppsSetting
		(AgentCodeIn, EnableAppsSetting, UpdBy, UpdDT, RecordState)
		  SELECT AgentCodeIn, EnableAppsSetting, UpdBy, UpdDT, RecordState
			FROM    
				OPENJSON(@pJson)		
			WITH (
			 AgentCodeIn VARCHAR(14), 
			 EnableAppsSetting VARCHAR(1), 
			 UpdBy BIGINT,
			 UpdDT DATETIME,
			 RecordState VARCHAR(1));        

		BEGIN TRY
				IF @sBeginTranCount = 0
				BEGIN
					BEGIN TRAN;
				END;

			--股東才可以進行APP設定
			IF EXISTS(SELECT 1 FROM #sDataSet_SunSetAgentProfileSetEnableAppsSetting ds WHERE  [dbo].[fnGetAgentIsShare](ds.AgentCodeIn,'N') = 'N')
			BEGIN
			    SET @pErrCode = 1000;
				SET @pErrMsg = N'不是股東,不能APP進行修改'
				RAISERROR(@pErrMsg,16,1);
			END	
			
			--Mary還會Save別的, 不能加上這個Check,
			--判断传过来的EnableAppsSetting 与原先的值是否一致 
			--IF EXISTS(SELECT 1 FROM #sDataSet_SunSetAgentProfileSetEnableAppsSetting ds INNER JOIN [dbo].[AgentProfileSet] aps ON ds.EnableAppsSetting = aps.EnableAppsSetting AND ds.AgentCodeIn = aps.AgentCodeIn)
			--BEGIN
			--	SET @pErrCode = 1000;
			--	SET @pErrMsg = N'EnableAppsSetting的值與原值相同'
			--	RAISERROR(@pErrMsg,16,1);
			--END

			DECLARE @sAgentCodeIn VARCHAR(14),
					@sEnableAppsSetting VARCHAR(1),
					@sUpdBy BIGINT;
			IF EXISTS(SELECT 1 FROM #sDataSet_SunSetAgentProfileSetEnableAppsSetting ds)
			BEGIN
				SELECT TOP 1 
					@sAgentCodeIn = ds.AgentCodeIn,
					@sEnableAppsSetting = ds.EnableAppsSetting,
					@sUpdBy = ds.UpdBy
				FROM #sDataSet_SunSetAgentProfileSetEnableAppsSetting ds
			END
			-- step1 set AgentProfileSet
			--新增時
			UPDATE ds
				SET RecordState = 'I'
			FROM #sDataSet_SunSetAgentProfileSetEnableAppsSetting  ds
			LEFT JOIN dbo.AgentProfileSet aps ON aps.AgentCodeIn = ds.AgentCodeIn 
			WHERE aps.AgentCodeIn IS NULL

			--Update
			UPDATE ds
				SET RecordState = (CASE WHEN ds.EnableAppsSetting = aps.EnableAppsSetting THEN '' ELSE  'U' END)
			FROM #sDataSet_SunSetAgentProfileSetEnableAppsSetting  ds
			INNER JOIN dbo.AgentProfileSet aps ON aps.AgentCodeIn = ds.AgentCodeIn 

			SELECT @sUpdateJson = (
				SELECT AgentCodeIn,EnableAppsSetting,UpdBy,RecordState 
		        FROM #sDataSet_SunSetAgentProfileSetEnableAppsSetting ds WHERE ds.RecordState IN('I','U') FOR JSON PATH  
			);

			----------***Log Param***--------------------------------------
			DECLARE @sRecBaseJson NVARCHAR(max), --Log Header: SpName,UpdUUID,UpdDataSource,LogGroup,UpdPlatform,RecTable
				    @sOldJson NVARCHAR(MAX),
					@sNewJson NVARCHAR(MAX),
					@sRecSpName VARCHAR(100) = OBJECT_NAME(@@PROCID);

			SELECT @sRecBaseJson = (
				SELECT SpName = @sRecSpName, UpdUUID = @sUpdUUID, UpdDataSource = @sUpdDataSource
					FOR JSON PATH							
			);
			SELECT @sOldJson = (
				SELECT aps.AgentCodeIn, aps.EnableAppsSetting, aps.UpdBy, aps.UpdDT, RecordState = 'U'
					FROM dbo.AgentProfileSet aps 
					INNER JOIN #sDataSet_SunSetAgentProfileSetEnableAppsSetting ds ON aps.AgentCodeIn = ds.AgentCodeIn
					WHERE  aps.EnableAppsSetting <> ds.EnableAppsSetting
					FOR JSON PATH
			);
			----------***End Log Param***--------------------------------------

			--insert data 到 #sDataSet_SunSetAgentProfileSetEnableAppsSettingVersion，为了Keep Version
			IF EXISTS (SELECT 1 FROM #sDataSet_SunSetAgentProfileSetEnableAppsSetting ds WHERE ds.RecordState IN('I','U','D'))
		    BEGIN
				INSERT INTO #sDataSet_SunSetAgentProfileSetEnableAppsSettingVersion
				(
					AgentCodeIn,
					EnableAppsSetting,
					UpdBy,
					UpdDT,
					RecordState
				)
				SELECT ds.AgentCodeIn, 
						EnableAppsSetting = CASE WHEN ds.RecordState = 'I' THEN 'N' ELSE   aps.EnableAppsSetting END, --因爲Save的是舊的版本, 所以EnableAppsSetting用之前的
						ds.UpdBy, 
						ds.UpdDT, 
						ds.RecordState
				FROM #sDataSet_SunSetAgentProfileSetEnableAppsSetting ds 
				LEFT JOIN dbo.AgentProfileSet aps ON ds.AgentCodeIn = aps.AgentCodeIn
				WHERE ds.RecordState IN('I','U')
		   END

           IF EXISTS (SELECT 1 FROM #sDataSet_SunSetAgentProfileSetEnableAppsSetting ds WHERE ds.RecordState IN('I','U','D'))
		   BEGIN
				EXEC [spa].[SetProcessAgentProfileSet]      @pBaseJson = @pBaseJson,
															  @pJson = @sUpdateJson,                 -- nvarchar(max)
															  @pMainCompNo = 10,    -- API 設置10
															  @pReturnResultSet = 'N',       -- char(1)
															  @pErrCode = @pErrCode OUTPUT, -- int
															  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

				IF ISNULL(@pErrMsg,'') <> ''
				BEGIN
					RAISERROR(@pErrMsg,16,1);
				END	
			END
			
			----------***Log WriteLog***--------------------------------------
           IF EXISTS (SELECT 1 FROM #sDataSet_SunSetAgentProfileSetEnableAppsSetting ds WHERE ds.RecordState IN('I','U','D'))
		   BEGIN

				SELECT @sNewJson  = (
					SELECT AgentCodeIn,EnableAppsSetting,UpdBy,RecordState 
					  FROM #sDataSet_SunSetAgentProfileSetEnableAppsSetting  
					  FOR JSON PATH
				);
			   
			   EXEC spa.WriteAgentProfileLog @pBaseJson =@pBaseJson, -- nvarchar(max)
										   @pRecBaseJson = @sRecBaseJson, -- nvarchar(max)
										   @pOldJson = @sOldJson, -- nvarchar(max)
										   @pNewJson = @sNewJson, -- nvarchar(max)
										   @pMainCompNo = @pMainCompNo, -- int
										   @pErrCode = @pErrCode OUTPUT, -- int
										   @pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)
			 	IF ISNULL(@pErrMsg,'') <> ''
				BEGIN
					RAISERROR(@pErrMsg,16,1);
				END		
			END		   
			----------***END Log WriteLog***-----------------------------------

			----------***Begin Keep Version***--------------------------------------
			IF EXISTS (SELECT 1 FROM #sDataSet_SunSetAgentProfileSetEnableAppsSettingVersion)
			BEGIN
				--keep AgentProfileCommSet的Version
				SELECT @sVersionJson = (
					SELECT ds.AgentCodeIn,
						   ds.EnableAppsSetting,
						   ds.UpdBy,
						   ds.UpdDT,
						   ds.RecordState
					FROM #sDataSet_SunSetAgentProfileSetEnableAppsSettingVersion ds	
					FOR JSON PATH
				);

				-- step2 QueProc處理	AgentProfileCommSetVersion&Dtl
				DECLARE @sSpParam VARCHAR(max),
						@sYearMth VARCHAR(6)

				SET @sSpParam = 
								'@pBaseJson=''' + CONVERT(varchar(200),@pBaseJson) + '''' +
								',@pJson=''' + CONVERT(varchar(200),@sVersionJson) + '''' +
								', @pMainCompNo=' + CONVERT(varchar(10),@pMainCompNo) +
								', @pReturnResultSet=''' + CONVERT(VARCHAR(20),@pReturnResultSet)  + '''' +
								', @pErrCode=@pErrCode OUTPUT' +
								', @pErrMsg=@pErrMsg OUTPUT'

				EXEC RollsMary.spa.GetRowId 10, 'eQueProcs', @sRowID OUTPUT
				INSERT INTO RollsMary.dbo.eQueProcs
					(
						RowID,
						wCompNo,
						wProcsType,
						wSpName,
						wSpParam,
						wStatus,
						wCrtDt,
						wCrtBy,
						wUpdDt,
						wUpdBy,
						wResponse,
						wPriority
					)
				VALUES
					(   
						@sRowID,             -- RowID - bigint
						@pMainCompNo,             -- wCompNo - int
						'AGENTPROFILE_COMMSET_VERSION',            -- wProcsType - varchar(50)
						'sunerp.spa.SetProcessAgentProfileCommSetVersion',            -- wSpName - varchar(50)
						 @sSpParam,           -- wSpParam - nvarchar(max)
						 'O',            -- wStatus - varchar(1)
						 SYSDATETIME(), -- wCrtDt - datetime2(7)
						 @sUpdBy,             -- wCrtBy - bigint
						 SYSDATETIME(), -- wUpdDt - datetime2(7)
						 @sUpdBy,             -- wUpdBy - bigint
						 N'',           -- wResponse - nvarchar(max)
						 5              -- wPriority - int
					)
				
				--keep RollsMary.dbo.eSettleItemSet的Version
				SELECT @sYearMth = CONCAT(msp.wYear,msp.wMonth)
				FROM RollsMary.dbo.mSettlePeriod msp WITH(NOLOCK)
				WHERE msp.wCompNo = 95 AND @sNow BETWEEN msp.wStartDateTime AND msp.wEndDateTime; 
				
				IF ISNULL(@sYearMth,'') <> ''
				BEGIN
					SELECT @sRecCount = COUNT(1)
					FROM #sDataSet_SunSetAgentProfileSetEnableAppsSetting

					WHILE @sCurrIndex <= @sRecCount
					BEGIN
						SELECT @sAgentCodeIn = ds.AgentCodeIn,
							   @sEnableAppsSetting = ds.EnableAppsSetting
						FROM #sDataSet_SunSetAgentProfileSetEnableAppsSettingVersion ds
						WHERE ds.wRowNum = @sCurrIndex

						SET @sSpParam = 
								'@pAgentCodeIn=''' + @sAgentCodeIn + '''' +
								', @pYearMth=''' + @sYearMth + '''' +
								', @pEnableAppsSettle=' + @sEnableAppsSetting +
								', @pUpdBy=''' + CONVERT(VARCHAR(20),@sUpdBy)  + '''' +
								', @pTestMode=''' + CONVERT(VARCHAR(1),0)  + '''' +
								', @pErrCode=@pErrCode OUTPUT' + --@pErrCode same with [spa].[ExecuteQueProcs]
								', @pErrMsg=@pErrMsg OUTPUT'

						EXEC RollsMary.spa.GetRowId 10, 'eQueProcs', @sRowID OUTPUT
						INSERT INTO RollsMary.dbo.eQueProcs
							(
								RowID,
								wCompNo,
								wProcsType,
								wSpName,
								wSpParam,
								wStatus,
								wCrtDt,
								wCrtBy,
								wUpdDt,
								wUpdBy,
								wResponse,
								wPriority
							)
						VALUES
							(   
								@sRowID,             -- RowID - bigint
								@pMainCompNo,             -- wCompNo - int
								'ESETTLEITEMSET_VERSION',            -- wProcsType - varchar(50)
								'RollsMary.spa.SetProcessSettleItemSetVersion',            -- wSpName - varchar(50)
								 @sSpParam,           -- wSpParam - nvarchar(max)
								 'O',            -- wStatus - varchar(1)
								 SYSDATETIME(), -- wCrtDt - datetime2(7)
								 @sUpdBy,             -- wCrtBy - bigint
								 SYSDATETIME(), -- wUpdDt - datetime2(7)
								 @sUpdBy,             -- wUpdBy - bigint
								 N'',           -- wResponse - nvarchar(max)
								 5              -- wPriority - int
							)

						SET @sCurrIndex = @sCurrIndex + 1;
					END
				END
			END
			----------***End Keep Version***--------------------------------------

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

					--Log Json SP Param  ***s***
					EXEC spa.WriteJsonSpLog   @sProcedureName,   @pBaseJson, @pJson,  @pErrCode,  @pErrMsg  -- ErrMsg Only Log,不會 OUTPUT
				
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
	      
        IF OBJECT_ID('tempdb..#sBaseDataSet_SunSetAgentProfileSetEnableAppsSetting') IS NOT NULL
            DROP TABLE #sBaseDataSet_SunSetAgentProfileSetEnableAppsSetting;
		IF OBJECT_ID('tempdb..#sDataSet_SunSetAgentProfileSetEnableAppsSetting') IS NOT NULL
			DROP TABLE #sDataSet_SunSetAgentProfileSetEnableAppsSetting;

    END;
GO
