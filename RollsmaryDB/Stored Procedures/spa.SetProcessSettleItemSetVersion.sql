SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessSettleItemSetVersion]
(
	/*
		版面：用於個人化ON/OFF AgentProfileSet的 wEnableAppsSettle 觸發去keep Version
	*/
	@pAgentCodeIn VARCHAR(14),
	@pYearMth VARCHAR(6),
	@pEnableAppsSettle VARCHAR(1),
	@pUpdBy	BIGINT,
	@pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode INT = 0 OUTPUT ,
	@pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	DECLARE @sMainCompNo BIGINT = 95,
		    @sNow				DATETIME2 = dbo.fnUTC8Now(),
			@sXML XML


	/* for demo	
	DECLARE @sRtnTable AS TABLE(
		RowID BIGINT
	)
	SELECT * FROM @sRtnTable;
	RETURN;
	 */

	CREATE TABLE #sSetProcessSettleItemSetVersion_eSettleItemSetVersion(
		wAgentCodeIn VARCHAR(14),
		wVersion INT
	)
	CREATE INDEX index_all ON #sSetProcessSettleItemSetVersion_eSettleItemSetVersion(wAgentCodeIn,wVersion)

	DECLARE @sBeginTranCount	INT = 0

	SET @sBeginTranCount = @@trancount;
    SELECT  @pErrCode = 0 ,
            @pErrMsg = '';

	BEGIN TRY	                
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

		IF SUNERP.dbo.fnGetAgentIsShare(@pAgentCodeIn,'N') = 'N'
		BEGIN
			SET @pErrCode = 1001
			SET @pErrMsg = N'戶口不是股東'
			RAISERROR(@pErrMsg,16,1)
		END

		IF ISNULL(@pYearMth,'') = '' OR LEN(@pYearMth) <> 6
		BEGIN
			SET @pErrCode = 1002
			SET @pErrMsg = N'pYearMth參數錯誤'
			RAISERROR(@pErrMsg,16,1)
		END

		;WITH cteAgentList AS(
			--下線
			SELECT ma.wAgentCodeIn
			FROM RollsMary.dbo.mAgent ma WITH(NOLOCK)
			WHERE ma.wUpLvlAgentCodeIn = @pAgentCodeIn AND
				  ma.wType = 'AGENT' AND
				  ma.wStatus IN ('A','I') AND
				  ma.wIsShareGrp = ''
		),cteVersion AS(
			SELECT cal.wAgentCodeIn, (ISNULL(MAX(sisv.wVersion),0) + 1) AS wVersion
			FROM cteAgentList cal
			LEFT JOIN RollsMary.dbo.eSettleItemSetVersion sisv ON sisv.wAgentCodeIn = cal.wAgentCodeIn
			GROUP BY cal.wAgentCodeIn
		)
		INSERT INTO #sSetProcessSettleItemSetVersion_eSettleItemSetVersion
		(
		    wAgentCodeIn,
		    wVersion
		)
		SELECT cv.wAgentCodeIn, cv.wVersion
		FROM cteVersion cv

		SET @sXML = (
			SELECT 0 AS RowID,
				   @sNow AS wCurDateTime,
				   ssisv.wAgentCodeIn,
				   LEFT(@pYearMth,4) AS wYear,
				   RIGHT(@pYearMth,2) AS wMonth,
				   ssisv.wVersion,
				   @pEnableAppsSettle AS wEnableAppsSettle,
				   @pUpdBy AS wUpdBy,
				   @sNow AS wUpdDt,
				   'I' AS RecordState
			FROM #sSetProcessSettleItemSetVersion_eSettleItemSetVersion ssisv		
			FOR XML RAW('Record'), ROOT('DataSet')); 


		EXEC RollsMary.spa.SetSettleItemSetVersion @pXML = @sXML,                 -- xml
		                                           @pMainCompNo = @sMainCompNo,             -- int
		                                           @pTestMode = @pTestMode,               -- int
		                                           @pNonceToken = '',            -- varchar(64)
		                                           @pReturnResultSet = 'N',       -- char(1)
		                                           @pErrCode = @pErrCode OUTPUT, -- int
		                                           @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END

		SET @sXML = (
			SELECT 0 AS RowID,
			    esisv.RowID AS wSettleItemSetVersionRid,
			    esis.wCompNo,
			    esis.wPeriodCodeIn,
			    esis.wChipCode,
			    esis.wSettleType,
			    esis.wType,
			    esis.wAgentCodeIn,
			    esis.wCompCodeIn,
			    esis.wAgentCodeIn01,
			    esis.wAgentCodeIn02,
			    esis.wAgentCodeIn03,
			    esis.wAgentCodeIn04,
			    esis.wAgentCodeIn05,
			    esis.wAgentCodeIn06,
			    esis.wAgentCodeIn07,
			    esis.wAgentCodeIn08,
			    esis.wAgentCodeIn09,
			    esis.wAgentCodeIn10,
			    esis.wIntroducerCodeIn01,
			    esis.wIntroducerCodeIn02,
			    esis.wRollTypeCode,
			    esis.wCompCommRate,
			    esis.wCommRate01,
			    esis.wCommRate02,
			    esis.wCommRate03,
			    esis.wCommRate04,
			    esis.wCommRate05,
			    esis.wCommRate06,
			    esis.wCommRate07,
			    esis.wCommRate08,
			    esis.wCommRate09,
			    esis.wCommRate10,
			    esis.wIntroCommRate01,
			    esis.wIntroCommRate02,
			    esis.wCompDrinkRate,
			    esis.wDrinkRate01,
			    esis.wDrinkRate02,
			    esis.wDrinkRate03,
			    esis.wDrinkRate04,
			    esis.wDrinkRate05,
			    esis.wDrinkRate06,
			    esis.wDrinkRate07,
			    esis.wDrinkRate08,
			    esis.wDrinkRate09,
			    esis.wDrinkRate10,
			    esis.wIntroDrinkRate01,
			    esis.wIntroDrinkRate02,
			    esis.wStatus,
			    esis.wUpdBy,
			    esis.wUpdDt,
			    esis.wDrinkToCashRate,
			    esis.wDrinkPeriod,
			    esis.wDrinkStatus,
			    esis.wUpdBy_Drink,
			    esis.wUpdDt_Drink,
			    esis.wEffectYearMth,
			    esis.wExpireYearMth,
			    esis.wDrinkToCashRate_Share,
			    esis.wLineGrp,
			    esis.wAgentLevel01,
			    esis.wAgentLevel02,
			    esis.wAgentLevel03,
			    esis.wAgentLevel04,
			    esis.wAgentLevel05,
			    esis.wAgentLevel06,
			    esis.wAgentLevel07,
			    esis.wAgentLevel08,
			    esis.wAgentLevel09,
			    esis.wAgentLevel10,
			    esis.wCurrCode,
			    esis.wFxRate,
			    esis.wSettleCurrCode,
			    esis.wRemark,
			    esis.wPlayType,
			    esis.wCageCodeIn,
			    esis.wRewardsCodeIn01,
			    esis.wRewardsCommRate01,
			    esis.wRewardsDrinkRate01,
				'I' AS RecordState
			FROM #sSetProcessSettleItemSetVersion_eSettleItemSetVersion ssisv
			INNER JOIN RollsMary.dbo.eSettleItemSetVersion esisv ON esisv.wAgentCodeIn = ssisv.wAgentCodeIn AND esisv.wVersion = ssisv.wVersion
			INNER JOIN RollsMary.dbo.eSettleItemSet esis ON esis.wAgentCodeIn = ssisv.wAgentCodeIn
			WHERE esis.wExpireYearMth = ''	
			FOR XML RAW('Record'), ROOT('DataSet')); 


		EXEC RollsMary.spa.SetSettleItemSetVersionDtl @pXML = @sXML,                 -- xml
													  @pMainCompNo = @sMainCompNo,             -- int
													  @pTestMode = @pTestMode,               -- int
													  @pNonceToken = '',            -- varchar(64)
													  @pReturnResultSet = 'N',       -- char(1)
													  @pErrCode = @pErrCode OUTPUT, -- int
													  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END

		SET @sXML = (
			SELECT 0 AS RowID,
			    esisv.RowID AS wSettleItemSetVersionRid,
			    esisl.wAgentCodeIn,
			    esisl.wLvlAgentCodeIn,
			    esisl.wAgentLevel,
			    esisl.wType,
			    esisl.wIsShareGrp,
			    esisl.wShareLevel,
				'I' AS RecordState
			FROM #sSetProcessSettleItemSetVersion_eSettleItemSetVersion ssisv
			INNER JOIN RollsMary.dbo.eSettleItemSetVersion esisv ON esisv.wAgentCodeIn = ssisv.wAgentCodeIn AND esisv.wVersion = ssisv.wVersion
			INNER JOIN RollsMary.dbo.eSettleItemSetLevel esisl ON esisl.wAgentCodeIn = ssisv.wAgentCodeIn
			WHERE esisl.wExpireYearMth = ''		
			FOR XML RAW('Record'), ROOT('DataSet')); 

		EXEC RollsMary.spa.SetSettleItemSetLevelVersionDtl @pXML = @sXML,                 -- xml
		                                                   @pMainCompNo = @sMainCompNo,             -- int
		                                                   @pTestMode = @pTestMode,               -- int
		                                                   @pNonceToken = '',            -- varchar(64)
		                                                   @pReturnResultSet = 'N',       -- char(1)
		                                                   @pErrCode = @pErrCode OUTPUT, -- int
		                                                   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END

		IF @sBeginTranCount = 0
			AND @@trancount > 0
        BEGIN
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
                IF @xstate != 0
                    ROLLBACK;

                -- Write Log
				EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, @sProcedureName,
					@pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
            END;
        ELSE
            THROW;             			
                              
    END CATCH;
END




GO
