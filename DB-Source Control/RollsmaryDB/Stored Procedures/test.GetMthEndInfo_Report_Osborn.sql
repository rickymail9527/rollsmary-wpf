SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetMthEndInfo_Report_Osborn]
(
    @pYearMth varchar(6),
	@pAgentCodeIn varchar(14),
	@pLineGrp nvarchar(10),
	@pTryRunMode varchar(2) = '0',	-- 0 - Normal, 1 - Try Run
	@pLocationGrp varchar(15) = ''

	/*
		版面: 月結出糧總表
	*/
	/*
		exec [test].[GetMthEndInfo_Report_Osborn] '201607', '', '', '0', 'All'
		exec [test].[GetMthEndInfo_Report_Osborn] '202309', '', '', '1', 'All'
	*/
)
AS
BEGIN
	SET NOCOUNT ON
	--SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error

	DECLARE @sAgentUnShowList TABLE
    (	
        wAgentCodeIn varchar(14) 
    );
	---------------
	DECLARE @sMthEndFxRate TABLE (
		wCurrCode VARCHAR(3),
		wToCurrCode VARCHAR(3),
		wFxRate NUMERIC(12, 6),
		wFxRateDivide NUMERIC(12, 6),
		wFxRateDaily NUMERIC(12, 6),
		wFxRateDivideDaily NUMERIC(12, 6)
		)

	INSERT INTO @sMthEndFxRate (
		wCurrCode,
		wToCurrCode,
		wFxRate,
		wFxRateDivide,
		wFxRateDaily,
		wFxRateDivideDaily
		)
	SELECT emefr.wCurrCode,
		emefr.wToCurrCode,
		emefr.wFxRate,
		emefr.wFxRateDivide,
		emefr.wFxRateDaily,
		emefr.wFxRateDivideDaily
	FROM dbo.eMthEndFxRate emefr
	WHERE emefr.wYearMth = @pYearMth
		AND emefr.wLineGrp = ''
		AND emefr.wType = 'MTH_END_SETTLE'

	INSERT INTO @sMthEndFxRate (
		wCurrCode,
		wToCurrCode,
		wFxRate,
		wFxRateDivide,
		wFxRateDaily,
		wFxRateDivideDaily
		)
	SELECT emefr.wCurrCode,
		emefr.wCurrCode,
		1,
		1,
		1,
		1
	FROM dbo.eMthEndFxRate emefr
	WHERE emefr.wYearMth = @pYearMth
		AND emefr.wLineGrp = ''
		AND emefr.wType = 'MTH_END_SETTLE'
		-- 2023-08-07 Osborn fix, 修正產生重複的 CurrCode FxRate
		AND NOT EXISTS(SELECT wCurrCode FROM @sMthEndFxRate WHERE wCurrCode=wToCurrCode AND wFxRate=1 AND wFxRateDivide=1)
	GROUP BY emefr.wCurrCode

	--------------------------------------------------------------------------------------	
	-- for suncity only
	--if (@pLineGrp = '') begin 
	--	--- SunCity Unshow List (Need not MonthEnd of 外團卡)
	--	--- Clear ZZ2000 at 2015/04/22 (嘉茵)
	--	Insert into @sAgentUnShowList
	--		select wAgentCodeIn from mAgent Where 
	--			(wAgentCode In ('AA24','XX2222', 'XX4444','XX5555','XX6699','ZZ1912','ZZ2447','ZZ2944')
	--			 or wAgentCode_Old In ('AA24','XX2222', 'XX4444','XX5555','XX6699','ZZ1912','ZZ2447','ZZ2944')
	--			)
	--			And wType='AGENT'
	--END
	--------------------------------------------------------------------------------------	

	IF (@pTryRunMode != '0')
	BEGIN 
		;WITH cteSettleTranDtl AS (
			SELECT estdtr.wAgentCodeIn,
				estdtr.wCompNo, estdtr.wCageCodeIn,
				estdtr.wCurrCode, -- 2023-09-26 Osborn add
				ISNULL(SUM((CASE WHEN mc.wDrinkGrp = 0 THEN estdtr.wCurTotDrinkRemain ELSE 0 END)), 0) AS wCurTotDrinkRemain_Share,
				ISNULL(SUM((CASE WHEN mc.wDrinkGrp = 1 THEN estdtr.wCurTotDrinkRemain ELSE 0 END)), 0) AS wCurTotDrinkRemain_NonShare
			FROM dbo.eSettleTranDtl_TryRun estdtr
			LEFT JOIN dbo.mCompany mc
				ON mc.wCompNo = estdtr.wSettleCompNo
			LEFT JOIn mCage cg
				ON cg.wCageCodeIn = estdtr.wSettleCageCodeIn
			WHERE estdtr.wYearMth = @pYearMth
				AND estdtr.wTranType = 'H'
				AND (
					estdtr.wLocationGrp = @pLocationGrp
					OR @pLocationGrp = 'All'
					)
			GROUP BY estdtr.wAgentCodeIn,
				estdtr.wCompNo, estdtr.wCageCodeIn,
				estdtr.wCurrCode -- 2023-09-26 Osborn add
		), cteSettleTranPointDtlSum AS (
			-- 前通用館積分, 前永利積分, 通用館本月積分, 永利本月積分, 贈送積分, 月息積分
			SELECT esttr.wAgentCodeIn,
				esttr.wSettleTranNo,
				esttr.wCurrCode, -- 2023-09-26 Osborn add
				SUM(CASE WHEN (estdstr.wProcessType = 'BONUS_POINT') THEN estdstr.wPoint / smefr.wFxRateDivideDaily ELSE 0 END) AS wBonusPointAmt,
				SUM(CASE WHEN (estdstr.wProcessType = 'MTHINT_POINT') THEN estdstr.wPoint / smefr.wFxRateDivideDaily ELSE 0 END) AS wMthIntPointAmt,
				SUM(CASE WHEN (
								estdstr.wProcessType = 'BF_POINT'
								AND ISNULL(estdstr.wDrinkGrp, '0') = '0'
								) THEN estdstr.wPoint / smefr.wFxRateDivideDaily ELSE 0 END) AS wBFPointAmt_Share,
				SUM(CASE WHEN (
								estdstr.wProcessType = 'BF_POINT'
								AND ISNULL(estdstr.wDrinkGrp, '0') = '1'
								) THEN estdstr.wPoint / smefr.wFxRateDivideDaily ELSE 0 END) AS wBFPointAmt_NonShare,
				SUM(CASE WHEN (
								estdstr.wProcessType = 'CURRENT_POINT'
								AND ISNULL(estdstr.wDrinkGrp, '0') = '0'
								) THEN estdstr.wPoint / smefr.wFxRateDivideDaily ELSE 0 END) AS wCurPointAmt_Share,
				SUM(CASE WHEN (
								estdstr.wProcessType = 'CURRENT_POINT'
								AND ISNULL(estdstr.wDrinkGrp, '0') = '1'
								) THEN estdstr.wPoint / smefr.wFxRateDivideDaily ELSE 0 END) AS wCurPointAmt_NonShare
			FROM dbo.eSettleTran_TryRun esttr
			INNER JOIN dbo.eSettleTranDtlSum_TryRun estdstr
				ON estdstr.wAgentCodeIn = esttr.wAgentCodeIn
					AND estdstr.wSettleTranNo = esttr.wSettleTranNo
			LEFT JOIN @sMthEndFxRate smefr
				ON smefr.wCurrCode = estdstr.wCurrCode
					AND smefr.wToCurrCode = esttr.wCurrCode
			WHERE esttr.wStatus <> 'X'
				AND esttr.wYearMth = @pYearMth
				AND estdstr.wProcessType IN ('BONUS_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT')
				AND estdstr.wTranType = 'H_PointExpDtl'
			GROUP BY esttr.wAgentCodeIn,
				esttr.wSettleTranNo,
				esttr.wCurrCode -- 2023-09-26 Osborn add
				
		), cteSettleTranDeductDtlSum AS (
			-- 通用館支出, 永利支出, 贈送積分支出, 月息積分支出
			SELECT esttr.wAgentCodeIn,
				esttr.wSettleTranNo,
				esttr.wCurrCode, -- 2023-09-26 Osborn add
				SUM(CASE WHEN (estdstr.wProcessType = 'BONUS_POINT') THEN estdstr.wPoint / smefr.wFxRateDivideDaily ELSE 0 END) AS wUsedBonusPointAmt,
				SUM(CASE WHEN (estdstr.wProcessType = 'MTHINT_POINT') THEN estdstr.wPoint / smefr.wFxRateDivideDaily ELSE 0 END) AS wUsedMthIntPointAmt,
				SUM(CASE WHEN (
								estdstr.wProcessType IN ('CURRENT_POINT', 'BF_POINT')
								AND ISNULL(estdstr.wDrinkGrp, '0') = '0'
								) THEN estdstr.wPoint / smefr.wFxRateDivideDaily ELSE 0 END) AS wUsedPointAmt_Share,
				SUM(CASE WHEN (
								estdstr.wProcessType IN ('CURRENT_POINT', 'BF_POINT')
								AND ISNULL(estdstr.wDrinkGrp, '0') = '1'
								) THEN estdstr.wPoint / smefr.wFxRateDivideDaily ELSE 0 END) AS wUsedPointAmt_NonShare
			FROM dbo.eSettleTran_TryRun esttr
			INNER JOIN dbo.eSettleTranDtlSum_TryRun estdstr
				ON estdstr.wAgentCodeIn = esttr.wAgentCodeIn
					AND estdstr.wSettleTranNo = esttr.wSettleTranNo
			LEFT JOIN @sMthEndFxRate smefr
				ON smefr.wCurrCode = estdstr.wCurrCode
					AND smefr.wToCurrCode = esttr.wCurrCode
			WHERE esttr.wStatus <> 'X'
				AND esttr.wYearMth = @pYearMth
				AND estdstr.wProcessType IN ('BONUS_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT')
				AND estdstr.wTranType = 'H_PointDeExp'
			GROUP BY esttr.wAgentCodeIn,
				esttr.wSettleTranNo,
				esttr.wCurrCode -- 2023-09-26 Osborn add
		), cteSettleTranDrinkToCash AS (
			-- 津貼折現額, 津貼折現收入
			SELECT esttr.wAgentCodeIn,
				esttr.wSettleTranNo,
				esttr.wCurrCode, -- 2023-09-26 Osborn add
				SUM(estdstr.wPoint / smefr.wFxRateDivideDaily) AS wDrinkToCashPoint,
				SUM((estdstr.wPoint * esttr.wDrinkToCashRate) / smefr.wFxRateDivideDaily) AS wDrinkToCashComm
			FROM dbo.eSettleTran_TryRun esttr
			INNER JOIN dbo.eSettleTranDtlSum_TryRun estdstr
				ON estdstr.wAgentCodeIn = esttr.wAgentCodeIn
					AND estdstr.wSettleTranNo = esttr.wSettleTranNo
			LEFT JOIN @sMthEndFxRate smefr
				ON smefr.wCurrCode = estdstr.wCurrCode
					AND smefr.wToCurrCode = esttr.wCurrCode
			WHERE esttr.wStatus <> 'X'
				AND esttr.wYearMth = @pYearMth
				AND estdstr.wTranType = 'H_DrinkToCash'
			GROUP BY esttr.wAgentCodeIn,
				esttr.wSettleTranNo,
				esttr.wCurrCode -- 2023-09-26 Osborn add
		), cteImpExpPoint AS (
			SELECT est.wAgentCodeIn, estds.wSettleTranNo,
			est.wCurrCode -- 2023-09-26 Osborn add
			FROM dbo.eSettleTran_TryRun est
			INNER JOIN dbo.eSettleTranDtlSum_TryRun estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
				AND estds.wSettleTranNo = est.wSettleTranNo
				AND estds.wGuid = est.wGuid
			WHERE est.wStatus <> 'X'
				AND est.wYearMth = @pYearMth
				AND estds.wTranType IN ('H_PointDeExp', 'H_CommDeExp')
			GROUP BY est.wAgentCodeIn, estds.wSettleTranNo,
			est.wCurrCode -- 2023-09-26 Osborn add
		), ctePenalty AS (
			SELECT est.wAgentCodeIn, estds.wSettleTranNo,
			est.wCurrCode, -- 2023-09-26 Osborn add
			SUM(ISNULL(estds.wExpense / smefr.wFxRateDivide, 0)) AS wPenatly
			FROM dbo.eSettleTran_TryRun est
			INNER JOIN dbo.eSettleTranDtlSum_TryRun estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			LEFT JOIN @sMthEndFxRate smefr
				ON smefr.wCurrCode = estds.wCurrCode
					AND smefr.wToCurrCode = est.wCurrCode
			WHERE (est.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
				AND est.wYearMth = @pYearMth
				AND est.wStatus <> 'X'
				AND estds.wProcessType = 'PENALTY'
			GROUP BY est.wAgentCodeIn, estds.wSettleTranNo,
			est.wCurrCode -- 2023-09-26 Osborn add
		), cteAdditionalFeeOrg AS (
			SELECT estaf.wAgentCodeIn, 
				'10_'+@pYearMth+'_M' AS wSettleTranNo, 
				estaf.wCurrCode, -- 2023-09-26 Osborn add
				SUM(estaf.wAmount) AS wAdditionalFeeOrg
			FROM dbo.eSettleTranAdditionalFee estaf
			WHERE (estaf.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
				AND estaf.wYearMth = @pYearMth
			GROUP BY estaf.wAgentCodeIn,estaf.wCurrCode -- 2023-09-26 Osborn add
		), cteAdditionalFeeDeduct AS (
			SELECT est.wAgentCodeIn, 
				'10_'+@pYearMth+'_M' AS wSettleTranNo, 
				est.wCurrCode, -- 2023-09-26 Osborn add
				SUM(ISNULL(estds.wExpense, 0)) AS wAdditionalFeeDeduct
			FROM dbo.eSettleTran_TryRun est
			INNER JOIN dbo.eSettleTranDtlSum_TryRun estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			WHERE est.wAgentCodeIn = @pAgentCodeIn
				AND est.wYearMth = @pYearMth
				AND est.wStatus <> 'X'
				AND estds.wTranType = 'H_CommDeAddFee'
				AND estds.wProcessType = 'ADDITIONAL_FEE'
			GROUP BY est.wAgentCodeIn,est.wCurrCode -- 2023-09-26 Osborn add

		), cteIOUSpecialCommList AS (
			SELECT estdtr.wAgentCodeIn,
			estdtr.wCurrCode, -- 2023-09-26 Osborn add
				SUM(
					  estdtr.wI_CommOrgHoldIOUSpecial+estdtr.wI_CommOrgExpireIOUSpecial+estdtr.wI_CommOrgBFIOUSpecial
					+ estdtr.wCI_CommOrgHoldIOUSpecial+estdtr.wCI_CommOrgExpireIOUSpecial+estdtr.wCI_CommOrgBFIOUSpecial
					+ estdtr.wS_CommOrgHoldIOUSpecial+estdtr.wS_CommOrgExpireIOUSpecial+estdtr.wS_CommOrgBFIOUSpecial
					) AS wSpecialComm
			FROM dbo.eSettleTranDtl_TryRun estdtr
			WHERE estdtr.wYearMth = @pYearMth
				AND estdtr.wTranType = 'D'
			GROUP BY estdtr.wAgentCodeIn,estdtr.wCurrCode -- 2023-09-26 Osborn add
		)

		SELECT mc.wCName AS wCompCName,
			cg.wCName AS wCageCName,
			ma.wAgentCode AS wAgentCode,
			ma.wAgentCode_Display AS wAgentCode_Display,
			ma.wCName AS wAgentCName,
			ma.wLineGrp AS wLineGrp,
			'' AS wDnAgentCode,
			'' AS wDnAgentCode_Display,
			'' AS wDnAgentCName,
			esttr.wCompNo,
			esttr.wCageCodeIn,
			esttr.wAgentCodeIn,
			'' AS wDnAgentCodeIn,
			esttr.wCurrCode,
			esttr.wCurrCode AS wCurrCodeLocal,
			NULL AS wFxRateCurrToLocal,
			NULL AS wFxRateDivideCurrToLocal,
			(esttr.wC_Roll) AS wC_RollOrg,
			(esttr.wC_Roll) AS wC_Roll,
			(esttr.wC_Comm) AS wC_Comm,
			(esttr.wC_Drink) AS wC_Drink,
			esttr.wS_Roll AS wS_RollOrg,
			esttr.wS_Roll,
			esttr.wS_Comm,
			esttr.wS_Drink,
			esttr.wI_Roll AS wI_RollOrg,
			esttr.wI_Roll,
			esttr.wI_Comm,
			esttr.wI_Drink,
			esttr.wCI_Roll AS wCI_RollOrg,
			esttr.wCI_Roll,
			esttr.wCI_Comm,
			esttr.wCI_Drink,
			ISNULL(esttr.wMI_Roll, 0) AS wMI_RollOrg,
			ISNULL(esttr.wMI_Roll, 0) AS wMI_Roll,
			ISNULL(esttr.wMI_Comm, 0) AS wMI_Comm,
			ISNULL(esttr.wMI_Drink, 0) AS wMI_Drink,
			esttr.wBFDrink,
			esttr.wBFExp,
			esttr.wBFExpDeduct,
			ISNULL(cafo.wAdditionalFeeOrg, 0) AS wAdditionalFeeOrg,
			ISNULL(cafd.wAdditionalFeeDeduct, 0) AS wAdditionalFeeDeduct,
			ISNULL(cp.wPenatly, 0) AS wPenaltyDeduct,
			esttr.wPenalty,
			esttr.wPenalty AS wBFPenalty,
			esttr.wCurTotComm,
			esttr.wCurTotDrink,
			esttr.wCurTotExp_Org,
			esttr.wCurTotExp,
			esttr.wCurTotExp_CardOrg,
			esttr.wCurTotExp_Card,
			esttr.wCurTotExpFxRate,
			ISNULL(std.wCurTotDrinkRemain_Share, 0) AS wCurTotDrinkRemain_Share,
			ISNULL(std.wCurTotDrinkRemain_NonShare, 0) AS wCurTotDrinkRemain_NonShare,
			esttr.wDrinkRemain,
			esttr.wDrinkToNextMonth,
			ISNULL(stdtc.wDrinkToCashComm, 0) AS wDrinkToCash, --esttr.wDrinkToCash,
			esttr.wExpRemain,
			esttr.wExpRemainFinal_Normal,
			esttr.wExpRemainFinal_Card,
			esttr.wCommission,
			esttr.wCommissionCutoff,
			esttr.wDrinkToCashRate,
			esttr.wLocationGrp,
			esttr.wGlobalPoint_InHKD,
			esttr.wGlobalPointUse_InHKD,
			esttr.wGlobalPointUse_InForeignCurr,
			esttr.wGlobalPointFxRateToLocal,
			NULL AS wFxRateCurrToHKD,
			NULL AS wFxRateDivideCurrToHKD,
			esttr.wCommissionCutoffHKD,
			'H' AS wTranType,
			'' AS wShowType,
			'' AS wPlayType,
			'' AS wChipCode,
			'N' AS wCustType,
			ISNULL(stpds.wBonusPointAmt, 0) AS wBonusPointAmt,
			ISNULL(stpds.wMthIntPointAmt, 0) AS wMthIntPointAmt,
			ISNULL(stpds.wBFPointAmt_Share, 0) AS wBFPointAmt_Share,
			ISNULL(stpds.wBFPointAmt_NonShare, 0) AS wBFPointAmt_NonShare,
			ISNULL(stpds.wCurPointAmt_Share, 0) AS wCurPointAmt_Share,
			ISNULL(stpds.wCurPointAmt_NonShare, 0) AS wCurPointAmt_NonShare,
			ISNULL(stdds.wUsedBonusPointAmt, 0) AS wUsedBonusPointAmt,
			ISNULL(stdds.wUsedMthIntPointAmt, 0) AS wUsedMthIntPointAmt,
			ISNULL(stdds.wUsedPointAmt_Share, 0) AS wUsedPointAmt_Share,
			ISNULL(stdds.wUsedPointAmt_NonShare, 0) AS wUsedPointAmt_NonShare,
			ISNULL(stdtc.wDrinkToCashPoint, 0) AS wDrinkToCashPoint,
			ISNULL(stdtc.wDrinkToCashPoint, 0) - ISNULL(stdtc.wDrinkToCashComm, 0) AS wDrinkToCashComm,
			ISNULL(esttr.wRewardsC_Comm, 0) + ISNULL(esttr.wRewardsS_Comm, 0)  + ISNULL(esttr.wRewardsI_Comm, 0)  + ISNULL(esttr.wRewardsCI_Comm, 0)  + ISNULL(esttr.wRewardsMI_Comm, 0)  AS wRewards_Comm
		FROM dbo.eSettleTran_TryRun esttr WITH (NOLOCK)
		LEFT JOIN dbo.mCompany mc
			ON mc.wCompNo = esttr.wCompNo
		LEFT JOIN dbo.mCage cg
			on cg.wCageCodeIn = esttr.wCageCodeIn
		LEFT JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = esttr.wAgentCodeIn
		LEFT JOIN cteSettleTranDtl std
			ON std.wAgentCodeIn = esttr.wAgentCodeIn
				AND esttr.wCompNo = std.wCompNo
				AND esttr.wCurrCode = std.wCurrCode -- 2023-09-26 Osborn add
				--AND esttr.wCageCodeIn = std.wCageCodeIn
		LEFT JOIN cteSettleTranPointDtlSum stpds
			ON stpds.wAgentCodeIn = esttr.wAgentCodeIn
				AND stpds.wSettleTranNo = esttr.wSettleTranNo
				AND stpds.wCurrCode = esttr.wCurrCode -- 2023-09-26 Osborn add
		LEFT JOIN cteSettleTranDeductDtlSum stdds
			ON stdds.wAgentCodeIn = esttr.wAgentCodeIn
				AND stdds.wSettleTranNo = esttr.wSettleTranNo
				AND stdds.wCurrCode = esttr.wCurrCode -- 2023-09-26 Osborn add
		LEFT JOIN cteSettleTranDrinkToCash stdtc
			ON stdtc.wAgentCodeIn = esttr.wAgentCodeIn
				AND stdtc.wSettleTranNo = esttr.wSettleTranNo
				AND stdtc.wCurrCode = esttr.wCurrCode -- 2023-09-26 Osborn add
		LEFT JOIN cteImpExpPoint ciep
			ON ciep.wAgentCodeIn = esttr.wAgentCodeIn
			AND ciep.wSettleTranNo = esttr.wSettleTranNo
			AND ciep.wCurrCode = esttr.wCurrCode -- 2023-09-26 Osborn add
		LEFT JOIN ctePenalty cp
			ON cp.wAgentCodeIn = esttr.wAgentCodeIn
			AND cp.wSettleTranNo = esttr.wSettleTranNo
			AND cp.wCurrCode = esttr.wCurrCode -- 2023-09-26 Osborn add
		LEFT JOIN cteAdditionalFeeOrg cafo
			ON cafo.wAgentCodeIn = esttr.wAgentCodeIn
			AND cafo.wSettleTranNo = esttr.wSettleTranNo
			AND cafo.wCurrCode = esttr.wCurrCode -- 2023-09-26 Osborn add
		LEFT JOIN cteAdditionalFeeDeduct cafd
			ON cafd.wAgentCodeIn = esttr.wAgentCodeIn
			AND cafd.wSettleTranNo = esttr.wSettleTranNo
			AND cafd.wCurrCode = esttr.wCurrCode -- 2023-09-26 Osborn add
		LEFT JOIN cteIOUSpecialCommList ciscl
			ON ciscl.wAgentCodeIn = esttr.wAgentCodeIn
			AND ciscl.wCurrCode = esttr.wCurrCode -- 2023-09-26 Osborn add
		WHERE esttr.wYearMth = @pYearMth
			AND mc.wStatus = 'A'
			AND esttr.wSettleLineGrp = @pLineGrp
			AND (
				esttr.wLocationGrp = @pLocationGrp
				OR @pLocationGrp = 'All'
				)
			AND ma.wAgentCodeIn NOT IN (
				SELECT wAgentCodeIn
				FROM @sAgentUnShowList
				)
			AND (
				@pAgentCodeIn = ''
				OR ma.wAgentCodeIn = @pAgentCodeIn
				)
			AND esttr.wStatus IN ('C', 'O')
			AND (
				esttr.wC_Roll <> 0
				OR esttr.wS_Roll <> 0
				OR esttr.wI_Roll <> 0
				OR esttr.wCI_Roll <> 0
				OR isnull(esttr.wMI_Roll, 0) <> 0
				OR esttr.wBFDrink <> 0
				OR esttr.wCurTotComm <> 0
				OR esttr.wCurTotDrink <> 0
				OR esttr.wBFExpDeduct <> 0
				OR esttr.wPenaltyDeduct <> 0
				OR esttr.wCurTotExp <> 0
				OR esttr.wCurTotExp_Card <> 0
				OR std.wCurTotDrinkRemain_Share <> 0
				OR std.wCurTotDrinkRemain_NonShare <> 0
				OR esttr.wCommissionCutoff <> 0
				OR ISNULL(stdtc.wDrinkToCashComm, 0) <> 0
				OR ciep.wAgentCodeIn IS NOT NULL
				OR ciscl.wSpecialComm <> 0
				)
		ORDER BY ma.wSort1,
			ma.wSort2,
			ma.wSort3
		OPTION (RECOMPILE);

	END
	ELSE 
	BEGIN 
		;WITH cteSettleTranDtl AS (
			SELECT estdtr.wAgentCodeIn,
				estdtr.wCompNo, estdtr.wCageCodeIn,
				estdtr.wCurrCode, -- 2023-09-26 Osborn add
				ISNULL(SUM((CASE WHEN mc.wDrinkGrp = 0 THEN estdtr.wCurTotDrinkRemain ELSE 0 END)), 0) AS wCurTotDrinkRemain_Share,
				ISNULL(SUM((CASE WHEN mc.wDrinkGrp = 1 THEN estdtr.wCurTotDrinkRemain ELSE 0 END)), 0) AS wCurTotDrinkRemain_NonShare
			FROM dbo.eSettleTranDtl estdtr
			LEFT JOIN dbo.mCompany mc
				ON mc.wCompNo = estdtr.wSettleCompNo
			LEFT JOIN dbo.mCage cg
				ON cg.wCageCodeIn = estdtr.wSettleCageCodeIn
			WHERE estdtr.wYearMth = @pYearMth
				AND estdtr.wTranType = 'H'
				AND (
					estdtr.wLocationGrp = @pLocationGrp
					OR @pLocationGrp = 'All'
					)
			GROUP BY estdtr.wAgentCodeIn,
				estdtr.wCompNo, estdtr.wCageCodeIn,
				estdtr.wCurrCode -- 2023-09-26 Osborn add
		), cteSettleTranPointDtlSum AS (
			-- 前通用館積分, 前永利積分, 通用館本月積分, 永利本月積分, 贈送積分, 月息積分
			SELECT esttr.wAgentCodeIn,
				esttr.wSettleTranNo,
				esttr.wCurrCode, -- 2023-09-26 Osborn add
				SUM(CASE WHEN (estdstr.wProcessType = 'BONUS_POINT') THEN estdstr.wPoint / smefr.wFxRateDivideDaily ELSE 0 END) AS wBonusPointAmt,
				SUM(CASE WHEN (estdstr.wProcessType = 'MTHINT_POINT') THEN estdstr.wPoint / smefr.wFxRateDivideDaily ELSE 0 END) AS wMthIntPointAmt,
				SUM(CASE WHEN (
								estdstr.wProcessType = 'BF_POINT'
								AND ISNULL(estdstr.wDrinkGrp, '0') = '0'
								) THEN estdstr.wPoint / smefr.wFxRateDivideDaily ELSE 0 END) AS wBFPointAmt_Share,
				SUM(CASE WHEN (
								estdstr.wProcessType = 'BF_POINT'
								AND ISNULL(estdstr.wDrinkGrp, '0') = '1'
								) THEN estdstr.wPoint / smefr.wFxRateDivideDaily ELSE 0 END) AS wBFPointAmt_NonShare,
				SUM(CASE WHEN (
								estdstr.wProcessType = 'CURRENT_POINT'
								AND ISNULL(estdstr.wDrinkGrp, '0') = '0'
								) THEN estdstr.wPoint / smefr.wFxRateDivideDaily ELSE 0 END) AS wCurPointAmt_Share,
				SUM(CASE WHEN (
								estdstr.wProcessType = 'CURRENT_POINT'
								AND ISNULL(estdstr.wDrinkGrp, '0') = '1'
								) THEN estdstr.wPoint / smefr.wFxRateDivideDaily ELSE 0 END) AS wCurPointAmt_NonShare
			FROM dbo.eSettleTran esttr
			INNER JOIN dbo.eSettleTranDtlSum estdstr
				ON estdstr.wAgentCodeIn = esttr.wAgentCodeIn
					AND estdstr.wSettleTranNo = esttr.wSettleTranNo
			LEFT JOIN @sMthEndFxRate smefr
				ON smefr.wCurrCode = estdstr.wCurrCode
					AND smefr.wToCurrCode = esttr.wCurrCode
			WHERE esttr.wStatus <> 'X'
				AND esttr.wYearMth = @pYearMth
				AND estdstr.wProcessType IN ('BONUS_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT')
				AND estdstr.wTranType = 'H_PointExpDtl'
			GROUP BY esttr.wAgentCodeIn,
				esttr.wSettleTranNo,
				esttr.wCurrCode -- 2023-09-26 Osborn add
				
		), cteSettleTranDeductDtlSum AS (
			-- 通用館支出, 永利支出, 贈送積分支出, 月息積分支出
			SELECT esttr.wAgentCodeIn,
				esttr.wSettleTranNo,
				esttr.wCurrCode, -- 2023-09-26 Osborn add
				SUM(CASE WHEN (estdstr.wProcessType = 'BONUS_POINT') THEN estdstr.wPoint / smefr.wFxRateDivideDaily ELSE 0 END) AS wUsedBonusPointAmt,
				SUM(CASE WHEN (estdstr.wProcessType = 'MTHINT_POINT') THEN estdstr.wPoint / smefr.wFxRateDivideDaily ELSE 0 END) AS wUsedMthIntPointAmt,
				SUM(CASE WHEN (
								estdstr.wProcessType IN ('CURRENT_POINT', 'BF_POINT')
								AND ISNULL(estdstr.wDrinkGrp, '0') = '0'
								) THEN estdstr.wPoint / smefr.wFxRateDivideDaily ELSE 0 END) AS wUsedPointAmt_Share,
				SUM(CASE WHEN (
								estdstr.wProcessType IN ('CURRENT_POINT', 'BF_POINT')
								AND ISNULL(estdstr.wDrinkGrp, '0') = '1'
								) THEN estdstr.wPoint / smefr.wFxRateDivideDaily ELSE 0 END) AS wUsedPointAmt_NonShare
			FROM dbo.eSettleTran esttr
			INNER JOIN dbo.eSettleTranDtlSum estdstr
				ON estdstr.wAgentCodeIn = esttr.wAgentCodeIn
					AND estdstr.wSettleTranNo = esttr.wSettleTranNo
			LEFT JOIN @sMthEndFxRate smefr
				ON smefr.wCurrCode = estdstr.wCurrCode
					AND smefr.wToCurrCode = esttr.wCurrCode
			WHERE esttr.wStatus <> 'X'
				AND esttr.wYearMth = @pYearMth
				AND estdstr.wProcessType IN ('BONUS_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT')
				AND estdstr.wTranType = 'H_PointDeExp'
			GROUP BY esttr.wAgentCodeIn,
				esttr.wSettleTranNo,
				esttr.wCurrCode -- 2023-09-26 Osborn add
		), cteSettleTranDrinkToCash AS (
			-- 津貼折現額, 津貼折現收入
			SELECT esttr.wAgentCodeIn,
				esttr.wSettleTranNo,
				esttr.wCurrCode, -- 2023-09-26 Osborn add
				SUM(estdstr.wPoint / smefr.wFxRateDivideDaily) AS wDrinkToCashPoint,
				SUM((estdstr.wPoint * esttr.wDrinkToCashRate) / smefr.wFxRateDivideDaily) AS wDrinkToCashComm
			FROM dbo.eSettleTran esttr
			INNER JOIN dbo.eSettleTranDtlSum estdstr
				ON estdstr.wAgentCodeIn = esttr.wAgentCodeIn
					AND estdstr.wSettleTranNo = esttr.wSettleTranNo
			LEFT JOIN @sMthEndFxRate smefr
				ON smefr.wCurrCode = estdstr.wCurrCode
					AND smefr.wToCurrCode = esttr.wCurrCode
			WHERE esttr.wStatus <> 'X'
				AND esttr.wYearMth = @pYearMth
				AND estdstr.wTranType = 'H_DrinkToCash'
			GROUP BY esttr.wAgentCodeIn,
				esttr.wSettleTranNo,
				esttr.wCurrCode -- 2023-09-26 Osborn add
		), cteImpExpPoint AS (
			SELECT est.wAgentCodeIn, estds.wSettleTranNo ,
			est.wCurrCode -- 2023-09-26 Osborn add
			FROM dbo.eSettleTran est
			INNER JOIN dbo.eSettleTranDtlSum estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
				AND estds.wSettleTranNo = est.wSettleTranNo
				AND estds.wGuid = est.wGuid
			WHERE est.wStatus <> 'X'
				AND est.wYearMth = @pYearMth
				AND estds.wTranType IN ('H_PointDeExp', 'H_CommDeExp')
			GROUP BY est.wAgentCodeIn, estds.wSettleTranNo,
			est.wCurrCode -- 2023-09-26 Osborn add
		), ctePenalty AS (
			SELECT est.wAgentCodeIn, estds.wSettleTranNo,
			est.wCurrCode, -- 2023-09-26 Osborn add
			SUM(ISNULL(estds.wExpense / smefr.wFxRateDivide, 0)) AS wPenatly
			FROM dbo.eSettleTran est
			INNER JOIN dbo.eSettleTranDtlSum estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			LEFT JOIN @sMthEndFxRate smefr
				ON smefr.wCurrCode = estds.wCurrCode
					AND smefr.wToCurrCode = est.wCurrCode
			WHERE (est.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
			AND est.wYearMth = @pYearMth
			AND est.wStatus <> 'X'
			AND estds.wProcessType = 'PENALTY'
			GROUP BY est.wAgentCodeIn, estds.wSettleTranNo,
			est.wCurrCode -- 2023-09-26 Osborn add
		), cteAdditionalFeeOrg AS (
			SELECT estaf.wAgentCodeIn, 
				'10_'+@pYearMth+'_M' AS wSettleTranNo, 
				estaf.wCurrCode, -- 2023-09-26 Osborn add
				SUM(estaf.wAmount) AS wAdditionalFeeOrg
			FROM dbo.eSettleTranAdditionalFee estaf
			WHERE (estaf.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
				AND estaf.wYearMth = @pYearMth
			GROUP BY estaf.wAgentCodeIn,
			estaf.wCurrCode -- 2023-09-26 Osborn add
		), cteAdditionalFeeDeduct AS (
			SELECT est.wAgentCodeIn, 
				'10_'+@pYearMth+'_M' AS wSettleTranNo, 
				est.wCurrCode, -- 2023-09-26 Osborn add
				SUM(ISNULL(estds.wExpense, 0)) AS wAdditionalFeeDeduct
			FROM dbo.eSettleTran est
			INNER JOIN dbo.eSettleTranDtlSum estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			WHERE est.wAgentCodeIn = @pAgentCodeIn
				AND est.wYearMth = @pYearMth
				AND est.wStatus <> 'X'
				AND estds.wTranType = 'H_CommDeAddFee'
				AND estds.wProcessType = 'ADDITIONAL_FEE'
			GROUP BY est.wAgentCodeIn,
			est.wCurrCode --2023-09-26 Osborn add

		), cteIOUSpecialCommList AS (
			SELECT estdtr.wAgentCodeIn,
			estdtr.wCurrCode, -- 2023-09-26 Osborn add
				SUM(
					  estdtr.wI_CommOrgHoldIOUSpecial+estdtr.wI_CommOrgExpireIOUSpecial+estdtr.wI_CommOrgBFIOUSpecial
					+ estdtr.wCI_CommOrgHoldIOUSpecial+estdtr.wCI_CommOrgExpireIOUSpecial+estdtr.wCI_CommOrgBFIOUSpecial
					+ estdtr.wS_CommOrgHoldIOUSpecial+estdtr.wS_CommOrgExpireIOUSpecial+estdtr.wS_CommOrgBFIOUSpecial
					) AS wSpecialComm
			FROM dbo.eSettleTranDtl estdtr
			WHERE estdtr.wYearMth = @pYearMth
				AND estdtr.wTranType = 'D'
			GROUP BY estdtr.wAgentCodeIn,
			estdtr.wCurrCode -- 2023-09-26 Osborn add
		)

		SELECT mc.wCName AS wCompCName,
			cg.wCName AS wCageCName,
			ma.wAgentCode AS wAgentCode,
			ma.wAgentCode_Display AS wAgentCode_Display,
			ma.wCName AS wAgentCName,
			ma.wLineGrp AS wLineGrp,
			'' AS wDnAgentCode,
			'' AS wDnAgentCode_Display,
			'' AS wDnAgentCName,
			esttr.wCompNo,
			esttr.wCageCodeIn,
			esttr.wAgentCodeIn,
			'' AS wDnAgentCodeIn,
			esttr.wCurrCode,
			esttr.wCurrCode AS wCurrCodeLocal,
			NULL AS wFxRateCurrToLocal,
			NULL AS wFxRateDivideCurrToLocal,
			(esttr.wC_Roll) AS wC_RollOrg,
			(esttr.wC_Roll) AS wC_Roll,
			(esttr.wC_Comm) AS wC_Comm,
			(esttr.wC_Drink) AS wC_Drink,
			esttr.wS_Roll AS wS_RollOrg,
			esttr.wS_Roll,
			esttr.wS_Comm,
			esttr.wS_Drink,
			esttr.wI_Roll AS wI_RollOrg,
			esttr.wI_Roll,
			esttr.wI_Comm,
			esttr.wI_Drink,
			esttr.wCI_Roll AS wCI_RollOrg,
			esttr.wCI_Roll,
			esttr.wCI_Comm,
			esttr.wCI_Drink,
			ISNULL(esttr.wMI_Roll, 0) AS wMI_RollOrg,
			ISNULL(esttr.wMI_Roll, 0) AS wMI_Roll,
			ISNULL(esttr.wMI_Comm, 0) AS wMI_Comm,
			ISNULL(esttr.wMI_Drink, 0) AS wMI_Drink,
			esttr.wBFDrink,
			esttr.wBFExp,
			esttr.wBFExpDeduct,
			ISNULL(cafo.wAdditionalFeeOrg, 0) AS wAdditionalFeeOrg,
			ISNULL(cafd.wAdditionalFeeDeduct, 0) AS wAdditionalFeeDeduct,
			ISNULL(cp.wPenatly, 0) AS wPenaltyDeduct,
			esttr.wPenalty,
			esttr.wPenalty AS wBFPenalty,
			esttr.wCurTotComm,
			esttr.wCurTotDrink,
			esttr.wCurTotExp_Org,
			esttr.wCurTotExp,
			esttr.wCurTotExp_CardOrg,
			esttr.wCurTotExp_Card,
			esttr.wCurTotExpFxRate,
			ISNULL(std.wCurTotDrinkRemain_Share, 0) AS wCurTotDrinkRemain_Share,
			ISNULL(std.wCurTotDrinkRemain_NonShare, 0) AS wCurTotDrinkRemain_NonShare,
			esttr.wDrinkRemain,
			esttr.wDrinkToNextMonth,
			ISNULL(stdtc.wDrinkToCashComm, 0) AS wDrinkToCash, --esttr.wDrinkToCash,
			esttr.wExpRemain,
			esttr.wExpRemainFinal_Normal,
			esttr.wExpRemainFinal_Card,
			esttr.wCommission,
			esttr.wCommissionCutoff,
			esttr.wDrinkToCashRate,
			esttr.wLocationGrp,
			esttr.wGlobalPoint_InHKD,
			esttr.wGlobalPointUse_InHKD,
			esttr.wGlobalPointUse_InForeignCurr,
			esttr.wGlobalPointFxRateToLocal,
			NULL AS wFxRateCurrToHKD,
			NULL AS wFxRateDivideCurrToHKD,
			esttr.wCommissionCutoffHKD,
			'H' AS wTranType,
			'' AS wShowType,
			'' AS wPlayType,
			'' AS wChipCode,
			'N' AS wCustType,
			ISNULL(stpds.wBonusPointAmt, 0) AS wBonusPointAmt,
			ISNULL(stpds.wMthIntPointAmt, 0) AS wMthIntPointAmt,
			ISNULL(stpds.wBFPointAmt_Share, 0) AS wBFPointAmt_Share,
			ISNULL(stpds.wBFPointAmt_NonShare, 0) AS wBFPointAmt_NonShare,
			ISNULL(stpds.wCurPointAmt_Share, 0) AS wCurPointAmt_Share,
			ISNULL(stpds.wCurPointAmt_NonShare, 0) AS wCurPointAmt_NonShare,
			ISNULL(stdds.wUsedBonusPointAmt, 0) AS wUsedBonusPointAmt,
			ISNULL(stdds.wUsedMthIntPointAmt, 0) AS wUsedMthIntPointAmt,
			ISNULL(stdds.wUsedPointAmt_Share, 0) AS wUsedPointAmt_Share,
			ISNULL(stdds.wUsedPointAmt_NonShare, 0) AS wUsedPointAmt_NonShare,
			ISNULL(stdtc.wDrinkToCashPoint, 0) AS wDrinkToCashPoint,
			ISNULL(stdtc.wDrinkToCashPoint, 0) - ISNULL(stdtc.wDrinkToCashComm, 0) AS wDrinkToCashComm,
			ISNULL(esttr.wRewardsC_Comm, 0) + ISNULL(esttr.wRewardsS_Comm, 0)  + ISNULL(esttr.wRewardsI_Comm, 0)  + ISNULL(esttr.wRewardsCI_Comm, 0)  + ISNULL(esttr.wRewardsMI_Comm, 0)  AS wRewards_Comm
		FROM dbo.eSettleTran esttr WITH (NOLOCK)
		LEFT JOIN dbo.mCompany mc
			ON mc.wCompNo = esttr.wCompNo
		LEFT JOIN dbo.mCage cg
			ON cg.wCageCodeIn = esttr.wCageCodeIn
		LEFT JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = esttr.wAgentCodeIn
		LEFT JOIN cteSettleTranDtl std
			ON std.wAgentCodeIn = esttr.wAgentCodeIn
				AND esttr.wCompNo = std.wCompNo
				AND esttr.wCurrCode = std.wCurrCode -- 2023-09-26 Osborn add
				--AND esttr.wCageCodeIn = std.wCageCodeIn
		LEFT JOIN cteSettleTranPointDtlSum stpds
			ON stpds.wAgentCodeIn = esttr.wAgentCodeIn
				AND stpds.wSettleTranNo = esttr.wSettleTranNo
				AND stpds.wCurrCode = esttr.wCurrCode -- 2023-09-26 Osborn add
		LEFT JOIN cteSettleTranDeductDtlSum stdds
			ON stdds.wAgentCodeIn = esttr.wAgentCodeIn
				AND stdds.wSettleTranNo = esttr.wSettleTranNo
				AND stdds.wCurrCode = esttr.wCurrCode -- 2023-09-26 Osborn add
		LEFT JOIN cteSettleTranDrinkToCash stdtc
			ON stdtc.wAgentCodeIn = esttr.wAgentCodeIn
				AND stdtc.wSettleTranNo = esttr.wSettleTranNo
				AND stdtc.wCurrCode = esttr.wCurrCode -- 2023-09-26 Osborn add
		LEFT JOIN cteImpExpPoint ciep
			ON ciep.wAgentCodeIn = esttr.wAgentCodeIn
			AND ciep.wSettleTranNo = esttr.wSettleTranNo
			AND ciep.wCurrCode = esttr.wCurrCode -- 2023-09-26 Osborn add
		LEFT JOIN ctePenalty cp
			ON cp.wAgentCodeIn = esttr.wAgentCodeIn
			AND cp.wSettleTranNo = esttr.wSettleTranNo
			AND cp.wCurrCode = esttr.wCurrCode -- 2023-09-26 Osborn add
		LEFT JOIN cteAdditionalFeeOrg cafo
			ON cafo.wAgentCodeIn = esttr.wAgentCodeIn
			AND cafo.wSettleTranNo = esttr.wSettleTranNo
			AND cafo.wCurrCode = esttr.wCurrCode -- 2023-09-26 Osborn add
		LEFT JOIN cteAdditionalFeeDeduct cafd
			ON cafd.wAgentCodeIn = esttr.wAgentCodeIn
			AND cafd.wSettleTranNo = esttr.wSettleTranNo
			AND cafd.wCurrCode = esttr.wCurrCode -- 2023-09-26 Osborn add
		LEFT JOIN cteIOUSpecialCommList ciscl
			ON ciscl.wAgentCodeIn = esttr.wAgentCodeIn
			AND ciscl.wCurrCode = esttr.wCurrCode -- 2023-09-26 Osborn add
		WHERE esttr.wYearMth = @pYearMth
			AND mc.wStatus = 'A'
			AND esttr.wSettleLineGrp = @pLineGrp
			AND (
				esttr.wLocationGrp = @pLocationGrp
				OR @pLocationGrp = 'All'
				)
			AND ma.wAgentCodeIn NOT IN (
				SELECT wAgentCodeIn
				FROM @sAgentUnShowList
				)
			AND (
				@pAgentCodeIn = ''
				OR ma.wAgentCodeIn = @pAgentCodeIn
				)
			AND esttr.wStatus IN ('C', 'O')
			AND (
				esttr.wC_Roll <> 0
				OR esttr.wS_Roll <> 0
				OR esttr.wI_Roll <> 0
				OR esttr.wCI_Roll <> 0
				OR isnull(esttr.wMI_Roll, 0) <> 0
				OR esttr.wBFDrink <> 0
				OR esttr.wCurTotComm <> 0
				OR esttr.wCurTotDrink <> 0
				OR esttr.wBFExpDeduct <> 0
				OR esttr.wPenaltyDeduct <> 0
				OR esttr.wCurTotExp <> 0
				OR esttr.wCurTotExp_Card <> 0
				OR std.wCurTotDrinkRemain_Share <> 0
				OR std.wCurTotDrinkRemain_NonShare <> 0
				OR esttr.wCommissionCutoff <> 0
				OR ISNULL(stdtc.wDrinkToCashComm, 0) <> 0
				OR ciep.wAgentCodeIn IS NOT NULL
				OR ciscl.wSpecialComm <> 0
				)
		ORDER BY ma.wSort1,
			ma.wSort2,
			ma.wSort3
		OPTION (RECOMPILE);

	END
END

GO
