SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[Sync_AgentProfileCommSet_To_eSettleItemSet_Monthly]
(
	/*
		版面:R#60786,[SP]To Mary--> Two way update commission setting (AgentProfileCommSet To Mary),每個月同步個人化設定的值到佣金設定表
		2020-06-28 OP#29498, eSettleItemSet 改為用 eSettleItemSetV2， 去掉wChipCode，wPlayType

		DECLARE @pErrCode INT,
				@pErrMsg NVARCHAR(200);
		EXEC SUNERP.spa.Sync_AgentProfileCommSet_To_eSettleItemSet_Monthly @pDate = '2019-07-31',        -- date
																		   @pShareAgentCodeIn = '',      -- varchar(14)
																		   @pShareDownAgentCodeIn = '',  -- varchar(14)
																		   @pTestMode = 0,               -- int
																		   @pErrCode = @pErrCode OUTPUT, -- int
																		   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		SELECT @pErrCode, @pErrMsg
	*/
	  @pDate DATE, 
	  @pShareAgentCodeIn VARCHAR(14), --股東
	  @pShareDownAgentCodeIn VARCHAR(14), --股東的直接下線
	  @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED; 

	DECLARE @sBeginTranCount	INT = 0,
			@sMainCompNo		INT = 95,
			@sNow				DATETIME2 = dbo.fnUTC8Now(),
			@sUpdBy				BIGINT = 1000000000,
			@sRecCount			INT = 0,
			@sCageYearMth		VARCHAR(6),
			@sCageYear			VARCHAR(4),
			@sCageMonth			VARCHAR(2),
			@sXML				XML,
			@sBaseJson			NVARCHAR(MAX),
			@sJson				NVARCHAR(MAX)

	--CREATE TABLE #sSync_TmpCurrRate
	--(
	--	wCurrCode VARCHAR(3),
	--	wCName NVARCHAR(30),
	--	wEName VARCHAR(30),
	--	wFxRate DECIMAL(18,6),
	--	wFxRateDivide DECIMAL(18,6),
	--	wFxRate_Mth DECIMAL(18,6),
	--	wFxRateDivide_Mth DECIMAL(18,6),
	--	wToCurrCode VARCHAR(3),
	--	wCurrCodeAvailable CHAR(1)
	--)

	--CREATE TABLE #sSync_CageInfo(
	--	wCompNo	INT,
	--	wCageCodeIn VARCHAR(14),
	--	wRollTypeCode VARCHAR(5),
	--	wCurrCode VARCHAR(3),
	--	wChipCode VARCHAR(10),
	--	wPlayType VARCHAR(10),
	--	wFxRate NUMERIC(12,6)
	--)
	--CREATE INDEX index_all ON #sSync_CageInfo(wCompNo,wCageCodeIn,wRollTypeCode,wCurrCode,wChipCode,wPlayType)

	CREATE TABLE #sSync_AgentProfileCommSet(
		wAgentCodeIn VARCHAR(14),
		wRollTypeCode VARCHAR(5),
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wCommRate02 NUMERIC(18, 4)
	)
	CREATE INDEX index_all ON #sSync_AgentProfileCommSet(wAgentCodeIn,wRollTypeCode,wCompNo,wCageCodeIn,wCurrCode)

	--CREATE TABLE #sSync_eSettleItemSet(
	--	wAgentCodeIn VARCHAR(14),
	--	wCompNo	INT,
	--	wCageCodeIn VARCHAR(14),
	--	wRollTypeCode VARCHAR(5),
	--	wCurrCode VARCHAR(3),
	--	wChipCode VARCHAR(10),
	--	wPlayType VARCHAR(10),
	--	wFxRate NUMERIC(12,6),
	--	wCommRate02 NUMERIC(18,4),
	--)
	--CREATE INDEX index_all ON #sSync_eSettleItemSet(wAgentCodeIn,wCompNo,wCageCodeIn,wRollTypeCode,wCurrCode,wChipCode,wPlayType)

	CREATE TABLE #sSync_eSettleItemSet(
		RowID BIGINT NOT NULL PRIMARY KEY,
		wItemSetCodeIn VARCHAR(14),
		wCompNo INT,
		wPeriodCodeIn VARCHAR(14),
		--wChipCode VARCHAR(10),
		wSettleType VARCHAR(10),
		wType VARCHAR(5),
		wAgentCodeIn VARCHAR(14),
		wCompCodeIn VARCHAR(10),
		wAgentCodeIn01 VARCHAR(14),
		wAgentCodeIn02 VARCHAR(14),
		wAgentCodeIn03 VARCHAR(14),
		wAgentCodeIn04 VARCHAR(14),
		wAgentCodeIn05 VARCHAR(14),
		wAgentCodeIn06 VARCHAR(14),
		wAgentCodeIn07 VARCHAR(14),
		wAgentCodeIn08 VARCHAR(14),
		wAgentCodeIn09 VARCHAR(14),
		wAgentCodeIn10 VARCHAR(14),
		wIntroducerCodeIn01 VARCHAR(14),
		wIntroducerCodeIn02 VARCHAR(14),
		wRollTypeCode VARCHAR(5),
		wCompCommRate NUMERIC(18, 4),
		wCommRate01 NUMERIC(18, 4),
		wCommRate02 NUMERIC(18, 4),
		wCommRate03 NUMERIC(18, 4),
		wCommRate04 NUMERIC(18, 4),
		wCommRate05 NUMERIC(18, 4),
		wCommRate06 NUMERIC(18, 4),
		wCommRate07 NUMERIC(18, 4),
		wCommRate08 NUMERIC(18, 4),
		wCommRate09 NUMERIC(18, 4),
		wCommRate10 NUMERIC(18, 4),
		wIntroCommRate01 NUMERIC(18, 4),
		wIntroCommRate02 NUMERIC(18, 4),
		wCompDrinkRate NUMERIC(18, 4),
		wDrinkRate01 NUMERIC(18, 4),
		wDrinkRate02 NUMERIC(18, 4),
		wDrinkRate03 NUMERIC(18, 4),
		wDrinkRate04 NUMERIC(18, 4),
		wDrinkRate05 NUMERIC(18, 4),
		wDrinkRate06 NUMERIC(18, 4),
		wDrinkRate07 NUMERIC(18, 4),
		wDrinkRate08 NUMERIC(18, 4),
		wDrinkRate09 NUMERIC(18, 4),
		wDrinkRate10 NUMERIC(18, 4),
		wIntroDrinkRate01 NUMERIC(18, 4),
		wIntroDrinkRate02 NUMERIC(18, 4),
		wStatus CHAR(1),
		wUpdBy BIGINT,
		wUpdDt DATETIME2(7),
		wDrinkToCashRate NUMERIC(18, 4),
		wDrinkPeriod INT,
		wDrinkStatus CHAR(1),
		wUpdBy_Drink BIGINT,
		wUpdDt_Drink DATETIME2(7),
		wEffectYearMth VARCHAR(6),
		wExpireYearMth VARCHAR(6),
		wDrinkToCashRate_Share NUMERIC(18, 4),
		wLineGrp NVARCHAR(10),
		wAgentLevel01 INT,
		wAgentLevel02 INT,
		wAgentLevel03 INT,
		wAgentLevel04 INT,
		wAgentLevel05 INT,
		wAgentLevel06 INT,
		wAgentLevel07 INT,
		wAgentLevel08 INT,
		wAgentLevel09 INT,
		wAgentLevel10 INT,
		wCurrCode VARCHAR(3),
		wFxRate NUMERIC(12, 6),
		wSettleCurrCode VARCHAR(3),
		wRemark NVARCHAR(100),
		--wPlayType VARCHAR(10),
		wCageCodeIn VARCHAR(14),
		wRewardsCodeIn01 VARCHAR(14),
		wRewardsCommRate01 NUMERIC(18, 4),
		wRewardsDrinkRate01 NUMERIC(18, 4),

		--下面是新值，輔助用
		wIsNeedUpdate VARCHAR(1),
		wNewCommRate02 NUMERIC(18, 4),
		wNewCommRate10 NUMERIC(18, 4)
	)
	CREATE INDEX index_all ON #sSync_eSettleItemSet(RowID,wAgentCodeIn,wCompNo,wCageCodeIn,wRollTypeCode,wCurrCode)

	CREATE TABLE #sSync_eSettleItemSetVersion(
		wAgentCodeIn VARCHAR(14),
		wVersion INT
	)
	CREATE INDEX index_all ON #sSync_eSettleItemSetVersion(wAgentCodeIn,wVersion)

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
        IF @sBeginTranCount = 0 
		BEGIN
        	BEGIN TRAN
        END

		IF ISNULL(@pShareAgentCodeIn,'') <> '' AND dbo.fnGetAgentIsShare(@pShareAgentCodeIn,'N') <> 'Y'
		BEGIN
			IF dbo.fnGetAgentIsShare(@pShareAgentCodeIn,'N') <> 'Y'
			BEGIN
				SET @pErrCode = 1001;
				SET @pErrMsg = CONCAT(@pShareAgentCodeIn,N'不是股東')
				RAISERROR(@pErrMsg,16,1)
			END
			ELSE IF dbo.fnGetIsAgentEnableAppsSettingOnAgentProfileSet(@pShareAgentCodeIn,'N') <> 'Y'
			BEGIN
				SET @pErrCode = 1002;
				SET @pErrMsg = CONCAT(@pShareAgentCodeIn,N'未開啟APPS SETTING')
				RAISERROR(@pErrMsg,16,1)
			END
		END

		IF ISNULL(@pShareDownAgentCodeIn,'') <> ''
		BEGIN
			IF dbo.fnGetAgentIsShare(@pShareDownAgentCodeIn,'Y') <> 'Y'
			BEGIN
				SET @pErrCode = 1003;
				SET @pErrMsg = CONCAT(@pShareDownAgentCodeIn,N'的上線不是股東')
				RAISERROR(@pErrMsg,16,1)
			END
			ELSE IF dbo.fnGetIsAgentEnableAppsSettingOnAgentProfileSet(@pShareDownAgentCodeIn,'Y') <> 'Y'
			BEGIN
				SET @pErrCode = 1004;
				SET @pErrMsg = CONCAT(@pShareDownAgentCodeIn,N'的上線未開啟APPS SETTING')
				RAISERROR(@pErrMsg,16,1)
			END
		END

		IF @pDate IS NULL
		BEGIN
			SET @pDate = GETDATE()
		END

		SELECT @sCageYearMth = CONCAT(msp.wYear,msp.wMonth), @sCageYear =  msp.wYear, @sCageMonth = msp.wMonth
		FROM RollsMary.dbo.mSettlePeriod msp WITH(NOLOCK)
		WHERE msp.wCompNo = @sMainCompNo AND @pDate BETWEEN msp.wStartDate AND msp.wEndDate;

		--已經不需要找出所有的組合了
		--INSERT INTO #sSync_TmpCurrRate
		--(
		--    wCurrCode,
		--    wCName,
		--    wEName,
		--    wFxRate,
		--    wFxRateDivide,
		--    wFxRate_Mth,
		--    wFxRateDivide_Mth,
		--    wToCurrCode,
		--    wCurrCodeAvailable
		--)      
		--SELECT wCurrCode,
		--	   wCName,
		--	   wEName,
		--	   wFxRate,
		--	   wFxRateDivide,
		--	   wFxRate_Mth,
		--	   wFxRateDivide_Mth,
		--	   wToCurrCode,
		--	   wCurrCodeAvailable
		--FROM [RollsMary].[dbo].[fnGetCurrList_All]('', 'HKD', '', '')

		--;WITH cteRollCombo AS(
		--	SELECT DISTINCT mrc.wLocationGrp, mrc.wPlayType, mrc.wChipCode, mrc.wCurrCode
		--	FROM RollsMary.dbo.mRollCombo mrc
		--	WHERE (mrc.wLocationGrp = 'mac01' AND mrc.wChipCode = 'HKD' AND mrc.wCurrCode IN ('HKD','CNY')) OR
		--		  (mrc.wLocationGrp = 'kor01' AND mrc.wChipCode = 'HKD' AND mrc.wCurrCode = 'HKD') OR
		--		  (mrc.wLocationGrp = 'aust01' AND mrc.wChipCode = 'HKD' AND mrc.wCurrCode = 'HKD') OR
		--		  mrc.wLocationGrp NOT IN ('mac01','kor01','aust01')
		--),cteRollTypeCode AS (
		--	SELECT 'CI' AS wRollTypeCode
		--	UNION ALL 
		--	SELECT 'S' AS wRollTypeCode
		--	UNION ALL 
		--	SELECT 'C' AS wRollTypeCode
		--),cteCageInfo AS(
		--	SELECT DISTINCT mcg.wCompNo, mcg.wCageCodeIn, crtc.wRollTypeCode, crc.wCurrCode, crc.wChipCode, crc.wPlayType, ISNULL(tcr.wFxRate_Mth,1) AS wFxRate
		--	FROM RollsMary.dbo.mCage mcg
		--	INNER JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = mcg.wCompNo
		--	INNER JOIN cteRollCombo crc ON crc.wLocationGrp = mc.wLocationGrp
		--	INNER JOIN RollsMary.dbo.mChip mc2 ON mc2.wCompNo = mcg.wCompNo AND mc2.wCageCodeIn = mcg.wCageCodeIn AND mc2.wChipCode = crc.wChipCode
		--	INNER JOIN cteRollTypeCode crtc ON 1 = 1
		--	LEFT JOIN #sSync_TmpCurrRate tcr ON tcr.wCurrCode = crc.wCurrCode
		--	WHERE mcg.wStatus = 'A' AND
		--		  mc.wStatus = 'A' AND
		--		  mc.wNotForRolling = 0 AND
		--		  mc2.wChipType IN ('A','AB')
		--)
		--INSERT INTO #sSync_CageInfo
		--(
		--    wCompNo,
		--    wCageCodeIn,
		--    wRollTypeCode,
		--    wCurrCode,
		--    wChipCode,
		--    wPlayType,
		--    wFxRate
		--)
		--SELECT cci.wCompNo,
		--	   cci.wCageCodeIn,
		--	   cci.wRollTypeCode,
		--	   cci.wCurrCode,
		--	   cci.wChipCode,
		--	   cci.wPlayType,
		--	   cci.wFxRate
		--FROM cteCageInfo cci

		;WITH cteShareAgent AS (
		    --股東
			SELECT ma.wAgentCodeIn ,wUpLvlAgentCodeIn = ''
			FROM  RollsMary.dbo.mAgent ma WITH(NOLOCK)
			INNER JOIN RollsMary.dbo.mAgentBal mab WITH(NOLOCK) ON ma.wAgentCodeIn = mab.wAgentCodeIn
			INNER JOIN dbo.AgentProfileSet aps WITH(NOLOCK) ON aps.AgentCodeIn = ma.wAgentCodeIn
			WHERE (mab.wCapitalAmt > 0 OR mab.wForeignCapitalAmt > 0) AND
				   ma.wStatus IN ('A','I') AND
				   aps.EnableAppsSetting = 'Y' AND--EnableAppsSetting = 'Y'才生效
				   (ma.wAgentCodeIn = @pShareAgentCodeIn OR ISNULL(@pShareAgentCodeIn,'') = '')
			GROUP BY ma.wAgentCodeIn
		),cteDownAgent AS (
		   --下線
			SELECT ma.wAgentCodeIn,ma.wUpLvlAgentCodeIn
			FROM RollsMary.dbo.mAgent ma WITH(NOLOCK)
			INNER JOIN cteShareAgent sa ON ma.wUpLvlAgentCodeIn = sa.wAgentCodeIn
			WHERE ma.wType = 'AGENT' AND
				  ma.wStatus IN ('A','I') AND
				  ma.wIsShareGrp = '' AND
				  (ma.wAgentCodeIn = @pShareDownAgentCodeIn OR ISNULL(@pShareDownAgentCodeIn,'') = '')
		),cteConditionSet AS (
		    --有獨立戶口設定或者上線有設定的戶口才需要同步
			SELECT DISTINCT cda.wAgentCodeIn, 
				   cda.wUpLvlAgentCodeIn,
				   ISNULL(ap.IsDefaultSetting,'Y') AS wIsDefaultSetting
			FROM cteDownAgent cda 
			LEFT JOIN SUNERP.dbo.AgentProfileConditionSet ap WITH(NOLOCK) ON ap.AgentCodeIn = cda.wAgentCodeIn AND ap.RecStatus = 'A' AND ap.ProfileTranType = 'I'
		),cteAllAgentProfileCommSet AS(
			SELECT DISTINCT apcs.AgentCodeIn AS wAgentCodeIn,
				   apcs.ProfileTranType AS wProfileTranType,
				   CASE apcs.RollTypeGroup WHEN 'IOU' THEN 'CI'
										   WHEN 'CAPTITAL' THEN 'S'
										   WHEN 'CASH' THEN 'C'
										   ELSE '' END AS wRollTypeCode,
				   apcs.CompNo AS wCompNo,
				   apcs.CageCodeIn AS wCageCodeIn,
				   apcs.CurrCode AS wCurrCode,
				   apcs.CommRate AS wCommRate
			FROM dbo.AgentProfileCommSet apcs
			WHERE apcs.RecStatus = 'A' AND
				  apcs.CageYear = @sCageYear AND
				  apcs.CageMonth = @sCageMonth AND
				  apcs.BaseLevel = 4 AND
				  apcs.RollTypeGroup IN ('IOU','CAPTITAL','CASH')
		),cteAgentProfileCommSet AS(
			SELECT ccs.wAgentCodeIn,caapcs.wRollTypeCode,caapcs.wCompNo,caapcs.wCageCodeIn,caapcs.wCurrCode,caapcs.wCommRate
			FROM cteConditionSet ccs
			INNER JOIN cteAllAgentProfileCommSet caapcs ON caapcs.wAgentCodeIn = ccs.wAgentCodeIn 
			WHERE ccs.wIsDefaultSetting = 'N' AND
				  caapcs.wProfileTranType = 'I'

			UNION ALL

			SELECT ccs.wAgentCodeIn,caapcs.wRollTypeCode,caapcs.wCompNo,caapcs.wCageCodeIn,caapcs.wCurrCode,caapcs.wCommRate
			FROM cteConditionSet ccs
			INNER JOIN cteAllAgentProfileCommSet caapcs ON caapcs.wAgentCodeIn = ccs.wUpLvlAgentCodeIn 
			WHERE ccs.wIsDefaultSetting = 'Y' AND
				  caapcs.wProfileTranType = 'D' 
		)
		INSERT INTO #sSync_AgentProfileCommSet
		(
		    wAgentCodeIn,
		    wRollTypeCode,
		    wCompNo,
		    wCageCodeIn,
		    wCurrCode,
		    wCommRate02
		)
		SELECT capcs.wAgentCodeIn,
			   capcs.wRollTypeCode,
			   capcs.wCompNo,
			   capcs.wCageCodeIn,
			   capcs.wCurrCode,
			   capcs.wCommRate/10
		FROM cteAgentProfileCommSet capcs

		;WITH cteSyncAgentList AS(
			SELECT DISTINCT sapcs.wAgentCodeIn
			FROM #sSync_AgentProfileCommSet sapcs
		)
		INSERT INTO #sSync_eSettleItemSet
		(
		    RowID,
		    wItemSetCodeIn,
		    wCompNo,
		    wPeriodCodeIn,
		    --wChipCode,
		    wSettleType,
		    wType,
		    wAgentCodeIn,
		    wCompCodeIn,
		    wAgentCodeIn01,
		    wAgentCodeIn02,
		    wAgentCodeIn03,
		    wAgentCodeIn04,
		    wAgentCodeIn05,
		    wAgentCodeIn06,
		    wAgentCodeIn07,
		    wAgentCodeIn08,
		    wAgentCodeIn09,
		    wAgentCodeIn10,
		    wIntroducerCodeIn01,
		    wIntroducerCodeIn02,
		    wRollTypeCode,
		    wCompCommRate,
		    wCommRate01,
		    wCommRate02,
		    wCommRate03,
		    wCommRate04,
		    wCommRate05,
		    wCommRate06,
		    wCommRate07,
		    wCommRate08,
		    wCommRate09,
		    wCommRate10,
		    wIntroCommRate01,
		    wIntroCommRate02,
		    wCompDrinkRate,
		    wDrinkRate01,
		    wDrinkRate02,
		    wDrinkRate03,
		    wDrinkRate04,
		    wDrinkRate05,
		    wDrinkRate06,
		    wDrinkRate07,
		    wDrinkRate08,
		    wDrinkRate09,
		    wDrinkRate10,
		    wIntroDrinkRate01,
		    wIntroDrinkRate02,
		    wStatus,
		    wUpdBy,
		    wUpdDt,
		    wDrinkToCashRate,
		    wDrinkPeriod,
		    wDrinkStatus,
		    wUpdBy_Drink,
		    wUpdDt_Drink,
		    wEffectYearMth,
		    wExpireYearMth,
		    wDrinkToCashRate_Share,
		    wLineGrp,
		    wAgentLevel01,
		    wAgentLevel02,
		    wAgentLevel03,
		    wAgentLevel04,
		    wAgentLevel05,
		    wAgentLevel06,
		    wAgentLevel07,
		    wAgentLevel08,
		    wAgentLevel09,
		    wAgentLevel10,
		    wCurrCode,
		    wFxRate,
		    wSettleCurrCode,
		    wRemark,
		    --wPlayType,
		    wCageCodeIn,
		    wRewardsCodeIn01,
		    wRewardsCommRate01,
		    wRewardsDrinkRate01,
		    wIsNeedUpdate,
		    wNewCommRate02,
		    wNewCommRate10
		)
		SELECT esis.RowID,
			   esis.wItemSetCodeIn,
			   esis.wCompNo,
			   esis.wPeriodCodeIn,
			   --esis.wChipCode,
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
			   --esis.wPlayType,
			   esis.wCageCodeIn,
			   esis.wRewardsCodeIn01,
			   esis.wRewardsCommRate01,
			   esis.wRewardsDrinkRate01,
			   IIF(sapcs.wAgentCodeIn IS NOT NULL,'Y','N'),
			   IIF(sapcs.wAgentCodeIn IS NOT NULL,ISNULL(sapcs.wCommRate02,0),0),
			   IIF(sapcs.wAgentCodeIn IS NOT NULL,ISNULL(esis.wCommRate10,0) - (ISNULL(sapcs.wCommRate02,0) - ISNULL(esis.wCommRate02,0)),0) --代理的佣金要相應的減少或者增加
		FROM cteSyncAgentList csal
		INNER JOIN Rollsmary.dbo.eSettleItemSetV2 esis ON esis.wAgentCodeIn = csal.wAgentCodeIn
		LEFT JOIN #sSync_AgentProfileCommSet sapcs ON sapcs.wAgentCodeIn = esis.wAgentCodeIn AND 
													  sapcs.wRollTypeCode = esis.wRollTypeCode AND
													  sapcs.wCompNo = esis.wCompNo AND 
													  sapcs.wCageCodeIn = esis.wCageCodeIn AND
													  sapcs.wCurrCode = esis.wCurrCode AND
													  esis.wType =  'I' AND
													  (ISNULL(esis.wCommRate02,0) <> ISNULL(sapcs.wCommRate02,0) OR esis.wStatus <> 'C') AND --有可能金額相同但是為wStatus為O的
													  (ISNULL(esis.wCommRate10,0) - (ISNULL(sapcs.wCommRate02,0) - ISNULL(esis.wCommRate02,0))) >= 0 --負數暫時不update，但是最好需要提示
														
		WHERE esis.wExpireYearMth = ''


		--begin Keep 改之前的 Version
		;WITH cteAgentList AS(
			SELECT ssis.wAgentCodeIn
			FROM #sSync_eSettleItemSet ssis
			GROUP BY ssis.wAgentCodeIn
		),cteVersion AS(
			SELECT cal.wAgentCodeIn, (ISNULL(MAX(sisv.wVersion),0) + 1) AS wVersion
			FROM cteAgentList cal
			LEFT JOIN RollsMary.dbo.eSettleItemSetV2Version sisv ON sisv.wAgentCodeIn = cal.wAgentCodeIn
			GROUP BY cal.wAgentCodeIn
		)
		INSERT INTO #sSync_eSettleItemSetVersion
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
				   @sCageYear AS wYear,
				   @sCageMonth AS wMonth,
				   ssisv.wVersion,
				   'Y' AS wEnableAppsSettle,
				   @sUpdBy AS wUpdBy,
				   @sNow AS wUpdDt,
				   'I' AS RecordState
			FROM #sSync_eSettleItemSetVersion ssisv		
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
			    sesis.wCompNo,
			    sesis.wPeriodCodeIn,
			    --sesis.wChipCode,
			    sesis.wSettleType,
			    sesis.wType,
			    sesis.wAgentCodeIn,
			    sesis.wCompCodeIn,
			    sesis.wAgentCodeIn01,
			    sesis.wAgentCodeIn02,
			    sesis.wAgentCodeIn03,
			    sesis.wAgentCodeIn04,
			    sesis.wAgentCodeIn05,
			    sesis.wAgentCodeIn06,
			    sesis.wAgentCodeIn07,
			    sesis.wAgentCodeIn08,
			    sesis.wAgentCodeIn09,
			    sesis.wAgentCodeIn10,
			    sesis.wIntroducerCodeIn01,
			    sesis.wIntroducerCodeIn02,
			    sesis.wRollTypeCode,
			    sesis.wCompCommRate,
			    sesis.wCommRate01,
			    sesis.wCommRate02,
			    sesis.wCommRate03,
			    sesis.wCommRate04,
			    sesis.wCommRate05,
			    sesis.wCommRate06,
			    sesis.wCommRate07,
			    sesis.wCommRate08,
			    sesis.wCommRate09,
			    sesis.wCommRate10,
			    sesis.wIntroCommRate01,
			    sesis.wIntroCommRate02,
			    sesis.wCompDrinkRate,
			    sesis.wDrinkRate01,
			    sesis.wDrinkRate02,
			    sesis.wDrinkRate03,
			    sesis.wDrinkRate04,
			    sesis.wDrinkRate05,
			    sesis.wDrinkRate06,
			    sesis.wDrinkRate07,
			    sesis.wDrinkRate08,
			    sesis.wDrinkRate09,
			    sesis.wDrinkRate10,
			    sesis.wIntroDrinkRate01,
			    sesis.wIntroDrinkRate02,
			    sesis.wStatus,
			    sesis.wUpdBy,
			    sesis.wUpdDt,
			    sesis.wDrinkToCashRate,
			    sesis.wDrinkPeriod,
			    sesis.wDrinkStatus,
			    sesis.wUpdBy_Drink,
			    sesis.wUpdDt_Drink,
			    sesis.wEffectYearMth,
			    sesis.wExpireYearMth,
			    sesis.wDrinkToCashRate_Share,
			    sesis.wLineGrp,
			    sesis.wAgentLevel01,
			    sesis.wAgentLevel02,
			    sesis.wAgentLevel03,
			    sesis.wAgentLevel04,
			    sesis.wAgentLevel05,
			    sesis.wAgentLevel06,
			    sesis.wAgentLevel07,
			    sesis.wAgentLevel08,
			    sesis.wAgentLevel09,
			    sesis.wAgentLevel10,
			    sesis.wCurrCode,
			    sesis.wFxRate,
			    sesis.wSettleCurrCode,
			    sesis.wRemark,
			    --sesis.wPlayType,
			    sesis.wCageCodeIn,
			    sesis.wRewardsCodeIn01,
			    sesis.wRewardsCommRate01,
			    sesis.wRewardsDrinkRate01,
				'I' AS RecordState
			FROM #sSync_eSettleItemSetVersion ssisv
			INNER JOIN RollsMary.dbo.eSettleItemSetV2Version esisv ON esisv.wAgentCodeIn = ssisv.wAgentCodeIn AND esisv.wVersion = ssisv.wVersion
			INNER JOIN #sSync_eSettleItemSet sesis ON sesis.wAgentCodeIn = ssisv.wAgentCodeIn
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
			FROM #sSync_eSettleItemSetVersion ssisv
			INNER JOIN RollsMary.dbo.eSettleItemSetV2Version esisv ON esisv.wAgentCodeIn = ssisv.wAgentCodeIn AND esisv.wVersion = ssisv.wVersion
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

		ALTER TABLE [RollsMary].[dbo].[eSettleItemSetV2] DISABLE TRIGGER ALL

		--更新已经存在的組合，更新了股東的佣金的時候，需要相應地改代理的佣金
		UPDATE esis 
		SET esis.wCommRate10 = sesis.wNewCommRate10, esis.wCommRate02 = sesis.wNewCommRate02, esis.wStatus = 'C', esis.wUpdDt = @sNow, esis.wUpdBy = @sUpdBy
		FROM RollsMary.dbo.eSettleItemSetV2 esis
		INNER JOIN #sSync_eSettleItemSet sesis ON sesis.RowID = esis.RowID 
		WHERE sesis.wIsNeedUpdate = 'Y'

		ALTER TABLE [RollsMary].[dbo].[eSettleItemSetV2] ENABLE TRIGGER ALL

		--Log住進入當前月份的時候的AppsSetting
		IF NOT EXISTS(SELECT 1 FROM dbo.AgentProfileSetMonth WHERE CageYear = @sCageYear AND CageMonth = @sCageMonth)
		BEGIN
			SELECT @sBaseJson  = (
				SELECT @pTestMode AS TestMode, '' AS NonceToken, @sNow AS LastUpdDT  
				FOR JSON PATH
			);

			SELECT @sJson  = (
				SELECT  aps.AgentCodeIn, aps.EnableAppsSetting, @sCageYear AS CageYear, @sCageMonth AS CageMonth, 'I' AS RecordState  
				FROM dbo.AgentProfileSet aps
				WHERE (aps.AgentCodeIn = @pShareAgentCodeIn OR ISNULL(@pShareAgentCodeIn,'') = '')
				FOR JSON PATH
			);
					      
			EXEC spa.SetAgentProfileSetMonth @pBaseJson = @sBaseJson,             -- nvarchar(max)
											 @pJson = @sJson,                 -- nvarchar(max)
											 @pMainCompNo = @sMainCompNo,             -- int
											 @pReturnResultSet = 'N',       -- char(1)
											 @pErrCode = @pErrCode OUTPUT, -- int
											 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

			IF @pErrCode <> 0 BEGIN
				RAISERROR(@pErrMsg,16,1);
			END
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 
		BEGIN
            IF @pTestMode = 1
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
        
    --IF OBJECT_ID('tempdb..#sSync_TmpCurrRate') IS NOT NULL
    --    DROP TABLE #sSync_TmpCurrRate;
	--IF OBJECT_ID('tempdb..#sSync_CageInfo') IS NOT NULL
 --       DROP TABLE #sSync_CageInfo;
	IF OBJECT_ID('tempdb..#sSync_AgentProfileCommSet') IS NOT NULL
        DROP TABLE #sSync_AgentProfileCommSet;
	IF OBJECT_ID('tempdb..#sSync_eSettleItemSet') IS NOT NULL
		DROP TABLE #sSync_eSettleItemSet;
	IF OBJECT_ID('tempdb..#sSync_eSettleItemSetVersion') IS NOT NULL
		DROP TABLE #sSync_eSettleItemSetVersion;
END

GO
