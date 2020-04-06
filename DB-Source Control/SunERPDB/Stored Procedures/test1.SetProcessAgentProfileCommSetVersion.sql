SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test1].[SetProcessAgentProfileCommSetVersion]
    (
	/*
	版面: OP#30231 個人化Phase2 佣金設定Version
	2019-07-10 Create  ***s***
	DECLARE @sNow AS DATETIME = [dbo].[fnUTC8Now]();
	DECLARE   @pErrCode INT = 0 ,
				 @pErrMsg NVARCHAR(200);
		exec  [spa].[SetProcessAgentProfileCommSetVersion]
			N'{
					"TestMode": "0",
					"NonceToken": "",
					"LastUpdDT": "2019-06-20 11:33:23.46"
				}',
		    N'{
					"AgentCodeIn": "1000010183",
					"EnableAppsSetting": "Y",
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
			@sRowId BIGINT;

        
	SET @sBeginTranCount = @@trancount;

				----------Base Param------------------------------------
		DECLARE 
			@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now()  -- For Checking Update is valid

		SELECT * 
		INTO #sBaseDataSet_SunSetAgentProfileCommSetVersion
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SunSetAgentProfileCommSetVersion ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_SunSetAgentProfileCommSetVersion ds
		END
		---------- END Base Param------------------------------------

		SELECT  
			*
        INTO    #sDataSet_SunSetAgentProfileCommSetVersion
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
			IF EXISTS(SELECT 1 FROM #sDataSet_SunSetAgentProfileCommSetVersion ds WHERE  [dbo].[fnGetAgentIsShare](ds.AgentCodeIn,'Y') = 'N')
			BEGIN
			    SET @pErrCode = 1000;
				SET @pErrMsg = N'上線不是股東,不能APP進行修改'
				RAISERROR(@pErrMsg,16,1);
			END	
			
			--判断传过来的EnableAppsSetting 与原先的值是否一致 
			IF EXISTS(SELECT 1 FROM #sDataSet_SunSetAgentProfileCommSetVersion ds INNER JOIN [dbo].[AgentProfileSet] aps ON ds.EnableAppsSetting = aps.EnableAppsSetting AND ds.AgentCodeIn = aps.AgentCodeIn)
			BEGIN
				SET @pErrCode = 1000;
				SET @pErrMsg = N'EnableAppsSetting的值與原值相同'
				RAISERROR(@pErrMsg,16,1);
			END

			DECLARE @sUpLvlAgentCodeIn VARCHAR(14),
					@sEnableAppsSetting VARCHAR(1),
					@sUpdBy BIGINT;
			IF EXISTS(SELECT 1 FROM #sDataSet_SunSetAgentProfileCommSetVersion ds)
			BEGIN
				SELECT TOP 1 
					@sUpLvlAgentCodeIn = ds.AgentCodeIn,
					@sEnableAppsSetting = ds.EnableAppsSetting,
					@sUpdBy = ds.UpdBy
				FROM #sDataSet_SunSetAgentProfileCommSetVersion ds
			END
			-- step1 set AgentProfileSet
			UPDATE ds
				SET RecordState = 'U'
			FROM #sDataSet_SunSetAgentProfileCommSetVersion  ds
			INNER JOIN dbo.AgentProfileSet aps ON aps.AgentCodeIn = ds.AgentCodeIn 

			SELECT @sUpdateJson = (
				SELECT AgentCodeIn,EnableAppsSetting,UpdBy,RecordState 
		        FROM #sDataSet_SunSetAgentProfileCommSetVersion FOR JSON PATH  
			);
			  EXEC [spa].[SetProcessAgentProfileSet]      @pBaseJson = @pBaseJson,
														  @pJson = @sUpdateJson,                 -- nvarchar(max)
		                                                  @pMainCompNo = 10,    -- API 設置10
		                                                  @pReturnResultSet = 'N',       -- char(1)
		                                                  @pErrCode = @pErrCode OUTPUT, -- int
		                                                  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)



			-- step2 QueProc處理	AgentProfileCommSetVersion&Dtl
			DECLARE @sSpParam VARCHAR(300);
			SET @sSpParam = 
							'@pUpLvlAgentCodeIn=''' + CONVERT(varchar(14),@sUpLvlAgentCodeIn) + '''' + 
							', @pEnableAppsSetting=''' + CONVERT(varchar(1),@sEnableAppsSetting) + '''' + 
							', @pMainCompNo=' + CONVERT(varchar(10),@pMainCompNo) + 
							', @pUpdBy=' + CONVERT(VARCHAR(20), @sUpdBy) +
							', @pTestMode=''' + CONVERT(VARCHAR(20),@sTestMode)  + '''' +
							', @pErrCode=@pErrCode OUTPUT' + --@pErrCode same with [spa].[ExecuteQueProcs]
							', @pErrMsg=@pErrMsg OUTPUT'	--@pErrMsg same with [spa].[ExecuteQueProcs]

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
					'sunerp.spa.SetAgentProfileCommSetVersion',            -- wSpName - varchar(50)
					 @sSpParam,           -- wSpParam - nvarchar(max)
					 'O',            -- wStatus - varchar(1)
					 SYSDATETIME(), -- wCrtDt - datetime2(7)
					 @sUpdBy,             -- wCrtBy - bigint
					 SYSDATETIME(), -- wUpdDt - datetime2(7)
					 @sUpdBy,             -- wUpdBy - bigint
					 N'',           -- wResponse - nvarchar(max)
					 5              -- wPriority - int
				)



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

	      
        IF OBJECT_ID('tempdb..#sBaseDataSet_SunSetAgentProfileCommSetVersion') IS NOT NULL
            DROP TABLE #sBaseDataSet_SunSetAgentProfileCommSetVersion;
		IF OBJECT_ID('tempdb..#sDataSet_SunSetAgentProfileCommSetVersion') IS NOT NULL
			DROP TABLE #sDataSet_SunSetAgentProfileCommSetVersion;

    END;
GO
