SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiSet].[SUN_SyncAccountStatus]
(
	/*
	版面：OP#35685,[新會籍] 一熊API特批會籍解凍狀態sync過mary
	2019-12-27, 更新時要update時間（dbo.mAgent.wUpdDt）
	2019-12-30_10:18:29  調用 [spa].[SetAgentIdentity] 去掉一個參數 因為這個SP還沒上Live

	DECLARE   @pErrCode INT = 0 ,
			  @pErrMsg NVARCHAR(200);
	EXEC apiSet.SUN_SyncAccountStatus N'{"TestMode": 0,"NonceToken": "","LastUpdDT": "2019-12-18"}',
		 N'{ "action": "update",
			"agentCodeIn": "1000010180",
			"deFreezeGift": "N",
			"deFreezeService": "N",
			"freezeGift": "Y",
			"freezeService": "Y" }','N',@pErrCode OUTPUT, @pErrMsg OUTPUT
	SELECT @pErrCode,@pErrMsg
	*/
   @pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
   @pJson NVARCHAR(MAX) , 
   @pReturnResultSet CHAR(1) = 'N', 
   @pErrCode  INT = 0 OUTPUT,
   @pErrMsg	  NVARCHAR(200) OUTPUT
)
AS 
BEGIN
        SET NOCOUNT ON;
        SET XACT_ABORT ON;
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		--------result set-----------
		--DECLARE @sResultSet TABLE (
		--  RowID  BIGINT
		--)     
		--SELECT * FROM @sResultSet; RETURN
		-------end result set--------

		DECLARE @sThisTableName VARCHAR(50) = 'mAgentIdentity' ,
            @sBeginTranCount	INT = 0 ,          
            @sRecCount			INT = 0,
	        @sCurrIndex		INT = 1,
			@sRowID				BIGINT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now();

        ----------Base Param------------------------------------
		DECLARE 
			@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now()  -- For Checking Update is valid

		SELECT * 
		INTO #sBaseDataSet_SUN_SyncAccountStatus
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SUN_SyncAccountStatus ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_SUN_SyncAccountStatus ds
		END
		---------- END Base Param------------------------------------

		SET @sBeginTranCount = @@trancount;
		SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
		
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY agentCodeIn ) ,
                *
        INTO    #sDataSet_SUN_SyncAccountStatus
        FROM    
			OPENJSON(@pJson)		
		WITH ([action] VARCHAR(10), agentCodeIn VARCHAR(14), deFreezeGift VARCHAR(1), deFreezeService VARCHAR(1), freezeGift VARCHAR(1), freezeService VARCHAR(1));  

		BEGIN TRY            
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

            IF EXISTS(SELECT 1 FROM #sDataSet_SUN_SyncAccountStatus ds LEFT JOIN mAgent ma ON ma.wAgentCodeIn = ds.agentCodeIn AND ma.wStatus IN ('A','I') WHERE ma.wAgentCodeIn IS NULL)
			BEGIN
			    SET @pErrCode = 1001;
				SET @pErrMsg = N'AgentCodeIn not found'
				RAISERROR(@pErrMsg,16,1);
			END

			IF EXISTS(SELECT 1 FROM #sDataSet_SUN_SyncAccountStatus WHERE deFreezeGift NOT IN ('Y','N') OR deFreezeService NOT IN ('Y','N') OR freezeGift NOT IN ('Y','N') OR freezeService NOT IN ('Y','N'))
			BEGIN
			    SET @pErrCode = 1001;
				SET @pErrMsg = N'Value must be "Y" or "N"(deFreezeGift,deFreezeService,freezeGift,freezeService)'
				RAISERROR(@pErrMsg,16,1);
			END

			DECLARE @sPorcessXML XML;

			;WITH cteLookUpLabel AS (
               SELECT da.agentCodeIn AS wAgentCodeIn, lu.wCode AS wType,
			          wValue = CASE lu.wCode 
				                 WHEN 'DE_FREEZE_GIFT' THEN da.deFreezeGift 
								 WHEN 'DE_FREEZE_SERVICE' THEN da.deFreezeService
								 WHEN 'FREEZE_GIFT' THEN da.freezeGift
								 WHEN 'FREEZE_SERVICE' THEN da.freezeService END
			   FROM dbo.mLookUp lu
			   INNER JOIN #sDataSet_SUN_SyncAccountStatus da ON 1=1
			   WHERE wType= 'AG_ID_MEMBER' AND wCode IN ('DE_FREEZE_GIFT','DE_FREEZE_SERVICE','FREEZE_GIFT','FREEZE_SERVICE')
			)
			SELECT ISNULL(ai.RowID,0) AS  RowID,lu.wAgentCodeIn, wDeptRid = dm.RowID, lu.wType,
					   lu.wValue,ISNULL(ai.wCurDateTime, @sNow) AS wCurDateTime, wUpdBy = 1000000000, wUpdDt = @sNow, wRemark = N'Suntrip 系統新增',
					   RecordState = IIF(ai.RowID IS NULL , 'I','U')
				INTO  #sUpdateLabelTemp
				FROM cteLookUpLabel lu
				INNER JOIN  dbo.mDepartment dm ON dm.wCode = 'MEMBER' AND dm.wActive = 'A' AND dm.wUserLineGrp = ''
				LEFT JOIN dbo.mAgentIdentity ai ON ai.wAgentCodeIn = lu.wAgentCodeIn AND wDeptRid = dm.RowID AND ai.wType = lu.wType
				WHERE ISNULL(ai.wValue, 'N') <> lu.wValue

			IF EXISTS(SELECT 1 FROM #sUpdateLabelTemp) BEGIN
				UPDATE dbo.mAgent SET wUpdDt = @sNow WHERE wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sUpdateLabelTemp);

				SELECT @sPorcessXML = (
					SELECT * FROM #sUpdateLabelTemp FOR XML RAW('Record'),ROOT('DataSet')
				 )

				--EXEC [spa].[SetAgentIdentity] @sPorcessXML,10,@pReturnResultSet,@sNonceToken,@pErrCode OUTPUT, @pErrMsg OUTPUT;
				EXEC [spa].[SetAgentIdentity] @sPorcessXML,10, @sNonceToken,@pErrCode OUTPUT, @pErrMsg OUTPUT;

				IF @pErrCode <> 0 BEGIN
					RAISERROR(@pErrMsg,16,1);
				END
			END

	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	IF @sTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
	        END
			
	    END TRY
	    BEGIN CATCH
			DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
        
            SET  @sErrorNum = ERROR_NUMBER();
            SET	 @sCatchErrorMessage = ERROR_MESSAGE();
			SET	 @xstate = XACT_STATE();
            SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
                                  @sCatchErrorMessage);
		
            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;
		
                    -- Write Log
                    EXEC spa.WriteErrorLog 10, 10, @sProcedureName,@pErrMsg,@sRtnCodeLog OUTPUT,@sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
	    END CATCH

		IF OBJECT_ID('tempdb..#sUpdateLabelTemp') IS NOT NULL
            DROP TABLE #sUpdateLabelTemp;
		IF OBJECT_ID('tempdb..#sBaseDataSet_SUN_SyncAccountStatus') IS NOT NULL
            DROP TABLE #sBaseDataSet_SUN_SyncAccountStatus;
		IF OBJECT_ID('tempdb..#sDataSet_SUN_SyncAccountStatus') IS NOT NULL
            DROP TABLE #sDataSet_SUN_SyncAccountStatus;
END
GO
