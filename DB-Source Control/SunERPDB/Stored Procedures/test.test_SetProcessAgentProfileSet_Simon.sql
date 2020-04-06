SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[test_SetProcessAgentProfileSet_Simon]
(
	  @pBaseJson NVARCHAR(MAX),
      @pJson NVARCHAR(MAX) , --AgentProfileSet Table相關Field的Json 
	  @pMainCompNo      INT,  ---API 就用 10 	  
	  @pReturnResultSet CHAR(1) = 'N',--Y/N  Y有Return RowID, N沒有Return 
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
/*
	版面: OP#30231 個人化Phase2 ON/OFF 股東是否可在APP進行修改,有處理Check的Logic

	DECLARE @sNow AS DATETIME = [dbo].[fnUTC8Now]();
	DECLARE   @pErrCode INT = 0 ,
				 @pErrMsg NVARCHAR(200);
		exec  [spa].[SetProcessAgentProfileSet]
			N'{
					"TestMode": "0",
					"NonceToken": "",
					"LastUpdDT": "2019-06-20 11:33:23.46"
				}',
		    N'{
					"AgentCodeIn": "1000010053",
					"EnableAppsSetting": "Y",
					"UpdBy":"0",
					"RecordState":"U"}',
			0,'Y',@pErrCode OUTPUT, @pErrMsg OUTPUT
		SELECT @pErrCode AS ErrCode, @pErrMsg AS ErrMsg
		SELECT * FROM dbo.AgentProfileSet WHERE UpdDT > @sNow
*/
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
		
		----------Base Param------------------------------------
		DECLARE 
			@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now() -- For Checking Update is valid

		SELECT * 
		INTO #sBaseDataSet_SetProcessAgentProfileSet
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7),
			UpdDataSource VARCHAR(50) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SetProcessAgentProfileSet sbds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(bds.TestMode, 0),
				@sNonceToken = ISNULL(bds.NonceToken, ''),
				@sLastUpdDT = ISNULL(bds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_SetProcessAgentProfileSet bds
		END
		---------- END Base Param------------------------------------

        DECLARE @sBeginTranCount	INT = 0 ,          
			@sNow				DATETIME2 = dbo.fnUTC8Now();
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
        
		CREATE TABLE #sDataSet_SetProcessAgentProfileSet( 
			RowNum BIGINT,
			AgentCodeIn VARCHAR(14), 
			EnableAppsSetting VARCHAR(1), 
			UpdBy BIGINT, 
			UpdDT DATETIME, 
			RecordState VARCHAR(1)
		);

		INSERT INTO #sDataSet_SetProcessAgentProfileSet
		     (RowNum,
			 AgentCodeIn, 
			 EnableAppsSetting, 
			 UpdBy,
			 UpdDT,
			 RecordState)
		SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY UpdDT ) ,
			 AgentCodeIn, 
			 EnableAppsSetting, 
			 UpdBy,
			 UpdDT,
			 RecordState
        FROM    
			OPENJSON(@pJson)		
		WITH (
         AgentCodeIn VARCHAR(14), EnableAppsSetting VARCHAR(1), UpdBy BIGINT, UpdDT DATETIME, RecordState VARCHAR(1));  
		       
        BEGIN TRY	  
			
			IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileSet WHERE ISNULL(AgentCodeIn,'') = '')
			BEGIN
			    SET @pErrCode = 1000;
				SET @pErrMsg = N'AgentCodeIn is Empty @SetProcessAgentProfileSet'
				RAISERROR(@pErrMsg,16,1);
			END

			IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileSet WHERE  ISNULL(EnableAppsSetting,'') = '')
			BEGIN
			    SET @pErrCode = 1000;
				SET @pErrMsg = N'EnableAppsSetting  is Empty @SetProcessAgentProfileSet'
				RAISERROR(@pErrMsg,16,1);
			END

			IF ISNULL(@pErrMsg,'') = '' AND  NOT EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileSet ds WHERE ds.RecordState IN('I','U','D'))
			BEGIN
				SET @pErrCode = 1001
				SET @pErrMsg = N'RecordState Must be I/U/D';
				RAISERROR(@pErrMsg,16,1);
			END

			IF ISNULL(@pErrMsg,'') = '' AND EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileSet ds WHERE ds.EnableAppsSetting NOT  IN('Y','N'))
			BEGIN	
				SET @pErrCode  = 1002
                SET @pErrMsg = N'EnableAppsSetting must be ''Y'' or ''N''';
				RAISERROR(@pErrMsg,16,1);
			END
				              
			IF @sBeginTranCount = 0
			BEGIN
				BEGIN TRAN;
			END;

			SELECT @pJson  = (
				SELECT  ds.AgentCodeIn, ds.EnableAppsSetting, ds.UpdBy, ds.UpdDT, ds.RecordState  
				FROM #sDataSet_SetProcessAgentProfileSet ds 
				FOR JSON PATH
			);
					      
			EXEC spa.SetAgentProfileSet @pBaseJson = @pBaseJson,             -- nvarchar(max)
				                        @pJson = @pJson,                 -- nvarchar(max)
				                        @pMainCompNo = @pMainCompNo,             -- int
				                        @pReturnResultSet = @pReturnResultSet,       -- char(1)
				                        @pErrCode = @pErrCode OUTPUT, -- int
				                        @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

			IF @pErrCode <> 0 BEGIN
				RAISERROR(@pErrMsg,16,1);
			END

			IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileSet ds  WHERE ds.EnableAppsSetting = 'Y')
			BEGIN
				DECLARE @sProcessXML XML;

				;WITH cteAllSyncAgent AS (
					 SELECT AgentCodeIn,UpLvlAgentCodeIn FROM  (
						SELECT ds.AgentCodeIn,ma.wUpLvlAgentCodeIn AS UpLvlAgentCodeIn 
						FROM  RollsMary.dbo.mAgent ma WITH(NOLOCK) 
						INNER JOIN dbo.AgentProfileConditionSet ds 
										ON ds.AgentCodeIn = ma.wAgentCodeIn AND ds.ProfileTranType = 'I' 
						INNER JOIN  #sDataSet_SetProcessAgentProfileSet dsaps ON ma.wUpLvlAgentCodeIn = dsaps.AgentCodeIn
						WHERE ((dbo.[fnGetAgentIsShare](ds.AgentCodeIn,'N') = 'Y' AND dbo.[fnGetIsAgentEnableAppsSettingOnAgentProfileSet](ds.AgentCodeIn,'N') ='Y') --ProfileTranType = 'I'有可能是股東或下線 -->股東
								OR ((dbo.[fnGetAgentIsShare](ds.AgentCodeIn,'Y') = 'Y' and dbo.[fnGetIsAgentEnableAppsSettingOnAgentProfileSet](ma.wUpLvlAgentCodeIn,'N') ='Y')))--ProfileTranType = 'I'有可能是股東或下線 -->下線
						UNION ALL
						SELECT ma.wAgentCodeIn AS AgentCodeIn,ma.wUpLvlAgentCodeIn AS UpLvlAgentCodeIn  
						FROM  RollsMary.dbo.mAgent ma WITH(NOLOCK) 
						INNER JOIN dbo.AgentProfileConditionSet ds 
									   ON ds.AgentCodeIn = ma.wUpLvlAgentCodeIn AND ds.ProfileTranType = 'D' AND ma.wType = 'AGENT' AND ma.wStatus IN ('A','I') AND ma.wIsShareGrp = ''
						INNER JOIN  #sDataSet_SetProcessAgentProfileSet dsaps ON ds.AgentCodeIn = dsaps.AgentCodeIn
						WHERE (dbo.[fnGetAgentIsShare](ds.AgentCodeIn,'N') = 'Y' and dbo.[fnGetIsAgentEnableAppsSettingOnAgentProfileSet](ds.AgentCodeIn,'N') ='Y') --ProfileTranType = 'D'時是股東
					  ) AS da 
					  GROUP BY AgentCodeIn,UpLvlAgentCodeIn
				)
				SELECT ISNULL(mi.RowID,0) AS RowID, sa.AgentCodeIn AS wAgentCodeIn, wDeptRid = dm.RowID, wType = 'DENY_CONTACT',
					   ISNULL(ap.IsMappingAssistantContact,ISNULL(aplvl.IsMappingAssistantContact,'N')) AS wValue,
					   wCurDateTime =ISNULL(mi.wCurDateTime,@sNow), wUpdBy = 1000000000, wUpdDt = @sNow, wRemark = N'股東下線設定',
					   RecordState = CASE WHEN ISNULL(mi.RowID,0) = 0 THEN 'I' ELSE 'U' END
				INTO #sDataSet_SyncAssistantContact
				FROM cteAllSyncAgent sa WITH(NOLOCK) 
				LEFT JOIN dbo.AgentProfileConditionSet ap ON ap.AgentCodeIn = sa.AgentCodeIn AND ap.ProfileTranType = 'I' AND ap.IsDefaultSetting = 'N' AND ap.RecStatus = 'A'
				LEFT JOIN dbo.AgentProfileConditionSet aplvl ON aplvl.AgentCodeIn = sa.UpLvlAgentCodeIn AND aplvl.ProfileTranType = 'D' AND aplvl.RecStatus = 'A'
				INNER JOIN RollsMary.dbo.mDepartment dm On dm.wCode = 'HOUSEKEEPER' AND dm.wActive = 'A' 
				LEFT JOIN RollsMary.dbo.mAgentIdentity mi ON mi.wAgentCodeIn = sa.AgentCodeIn AND mi.wDeptRid = dm.RowID AND mi.wType = 'DENY_CONTACT'
				WHERE ISNULL(mi.wValue,'N') <> ISNULL(ap.IsMappingAssistantContact,ISNULL(aplvl.IsMappingAssistantContact,'N'))

				IF @sTestMode = 999
				BEGIN
					SELECT *,UpdateType = 'SYNC' FROM  #sDataSet_SyncAssistantContact
				END

				IF EXISTS(SELECT 1 FROM #sDataSet_SyncAssistantContact)
				BEGIN
					--DECLARE @sRtnSetAgentIdentity TABLE (
					--  RowID BIGINT
					--)
					SET @sProcessXml  = (SELECT *,UpdateType = 'SYNC' FROM  #sDataSet_SyncAssistantContact FOR XML RAW('Record'),ROOT('DataSet'))
					-- INSERT INTO @sRtnSetAgentIdentity(RowID)
					EXEC [RollsMary].[spa].[SetAgentIdentity] @sProcessXml,@pMainCompNo,'N',NULL,@pErrCode OUTPUT,@pErrMsg OUTPUT
					IF @pErrCode > 0 BEGIN
						RAISERROR (@pErrMsg, 16, 1);
					END
				END
				---------END 同步配對助手接觸設定到Mary  --------------------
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
				    EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
					
                END;
            ELSE
                THROW;             			
                              
        END CATCH;
        
        IF OBJECT_ID('tempdb..#sBaseDataSet_SetProcessAgentProfileSet') IS NOT NULL
            DROP TABLE #sBaseDataSet_SetProcessAgentProfileSet;
        IF OBJECT_ID('tempdb..#sDataSet_SetProcessAgentProfileSet') IS NOT NULL
            DROP TABLE #sDataSet_SetProcessAgentProfileSet;
		IF OBJECT_ID('tempdb..#sDataSet_SyncAssistantContact') IS NOT NULL
			DROP TABLE #sDataSet_SyncAssistantContact;
    END;

GO
