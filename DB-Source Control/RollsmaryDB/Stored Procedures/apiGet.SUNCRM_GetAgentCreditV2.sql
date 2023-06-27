SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentCreditV2] (
    /*
		SUN CRM 1.5 GetAgentCreditV2

		exec [apiGet].[SUNCRM_GetAgentCreditV2] '1000010180'
	*/

    @pAgentCodeIn AS VARCHAR(14)
)
AS
BEGIN
    --For dbml
--	DECLARE @sTemp TABLE(
--		wAgentCodein VARCHAR(14),
--		wIOUContractNo VARCHAR(20), 
--		wCommissionConditionType NVARCHAR(50), 
--		wTotalCreditAmountHKD DECIMAL(18, 4),
--		wPresetCreditAmountHKD DECIMAL(18, 4),
--		wLastMonthTotalRollingAmountHKD DECIMAL(18, 4),
--		wLastMonthAvgCheckInAmountHKD DECIMAL(18, 4),
--		wAgentExpiredMarkerAmonutHKD DECIMAL(18, 4),
--		wAgentExpiredOperationMarkerAmountHKD DECIMAL(18, 4),
--		wAgentExpiredOverseaMarkerAmountHKD DECIMAL(18, 4),
--		wAgentNonExpiredMarkerAmonutHKD DECIMAL(18, 4),
--		wAgentNonExpiredOperationMarkerAmountHKD DECIMAL(18, 4),
--		wAgentNonExpiredOverseaMarkerAmountHKD DECIMAL(18, 4),
--		wAgentDnNonExpiredMarkerAmonutHKD DECIMAL(18, 4),
--		wAgentDnNonExpiredOperationMarkerAmountHKD DECIMAL(18, 4),
--		wAgentDnNonExpiredOverseaMarkerAmountHKD DECIMAL(18, 4),
--		wAgentDnExpiredMarkerAmonutHKD DECIMAL(18, 4),
--		wAgentDnExpiredOperationMarkerAmountHKD DECIMAL(18, 4),
--		wAgentDnExpiredOverseaMarkerAmountHKD DECIMAL(18, 4)
--	)
--SELECT
--	*
--FROM @sTemp
--RETURN;

DECLARE @sCommissionConditionType VARCHAR(20) = 'AGENT'
	   ,@sIOUContractNo NVARCHAR(50)
	   ,@sTotalCreditAmountHKD DECIMAL(18, 4) = 0
	   ,@sPresetCreditAmountHKD DECIMAL(18, 4) = 0
	   ,@sLastMonthTotalRollingAmountHKD DECIMAL(18, 4) = 0
	   ,@sLastMonthAvgCheckInAmountHKD DECIMAL(18, 4) = 0
	   ,@sAgentExpiredMarkerAmonutHKD DECIMAL(18, 4) = 0
	   ,@sAgentExpiredOperationMarkerAmountHKD DECIMAL(18, 4) = 0
	   ,@sAgentExpiredOverseaMarkerAmountHKD DECIMAL(18, 4) = 0
	   ,@sAgentExpiredPokerMarkerAmountHKD DECIMAL(18, 4) = 0
	   ,@sAgentNonExpiredMarkerAmonutHKD DECIMAL(18, 4) = 0
	   ,@sAgentNonExpiredOperationMarkerAmountHKD DECIMAL(18, 4) = 0
	   ,@sAgentNonExpiredOverseaMarkerAmountHKD DECIMAL(18, 4) = 0
	   ,@sAgentNonExpiredPokerMarkerAmountHKD DECIMAL(18, 4) = 0
	   ,@sAgentDnExpiredMarkerAmonutHKD DECIMAL(18, 4) = 0
	   ,@sAgentDnExpiredOperationMarkerAmountHKD DECIMAL(18, 4) = 0
	   ,@sAgentDnExpiredOverseaMarkerAmountHKD DECIMAL(18, 4) = 0
	   ,@sAgentDnExpiredPokerMarkerAmountHKD DECIMAL(18, 4) = 0
	   ,@sAgentDnNonExpiredMarkerAmonutHKD DECIMAL(18, 4) = 0
	   ,@sAgentDnNonExpiredOperationMarkerAmountHKD DECIMAL(18, 4) = 0
	   ,@sAgentDnNonExpiredOverseaMarkerAmountHKD DECIMAL(18, 4) = 0
	   ,@sAgentDnNonExpiredPokerMarkerAmountHKD DECIMAL(18, 4) = 0
	   ,@sCurDateTime DATETIME2
	   ,@sCurYearMth VARCHAR(6)
	   ,@sLastYearMth VARCHAR(6)
	   ,@sLastMonthStartDate DATE
	   ,@sLastMonthEndDate DATE

-- CurrLst 
SELECT
	wCurrCode
   ,wCName
   ,wEName
   ,wFxRate
   ,wFxRateDivide
   ,wFxRate_Mth
   ,wFxRateDivide_Mth
   ,wToCurrCode
   ,wCurrCodeAvailable INTO #sCurrLst
FROM dbo.fnGetCurrList_All('', 'HKD', '', '');

CREATE TABLE #sTmpGrpLevelList (
	wAgentCodeIn VARCHAR(14),
	wLvlAgentCodeIn VARCHAR(14)
)

SET @sCurDateTime = dbo.fnUTC8Now();
SET @sCurYearMth = FORMAT(@sCurDateTime, 'yyyyMM');
SET @sLastYearMth = FORMAT(DATEADD(MONTH, -1, @sCurDateTime), 'yyyyMM');

SELECT
	@sLastMonthStartDate = sp.wStartDate
   ,@sLastMonthEndDate = sp.wEndDate
FROM dbo.mSettlePeriod sp WITH (NOLOCK)
WHERE sp.wCompNo = 95
AND sp.wCageCodeIn = '9500000001'
AND sp.wYear + sp.wMonth = @sLastYearMth

CREATE TABLE #AgentSummaryCreditData
	(
		wAgentCodeIn VARCHAR(14)
		,wAgentCode NVARCHAR(40)
		,wAgentCode_Display NVARCHAR(60)
		,wCName NVARCHAR(60)
		,wAgentLevel INT
		,wIsDirectCreditAcc CHAR(1)
		
		,wUpLvlAgentCodeIn VARCHAR(14)
		,wUpLvlAgentCode_Display NVARCHAR(60)
		,wUpLvlCName NVARCHAR(60)

		,wURemark VARCHAR(20)

		,wCreditAmt NUMERIC(18,4)
		,wCapitalAmt NUMERIC(18,4)
		,wMthInterestAmt NUMERIC(18,4)	
		,wCreditCapitalAmt NUMERIC(18,4)
		,wCashLoanAmt NUMERIC(18,4)
		,wMasterCasinoCreditAmt NUMERIC(18,4)
		,wEXPCreditAmt NUMERIC(18,4)
		,wTTLEXPCreditAmt NUMERIC(18,4)
		,wCreditAmtYellow NUMERIC(18,4)
		,wCreditAmtForeign NUMERIC(18,4)
		,wPokerCreditAmt NUMERIC(18,4)

		,wFreezeAmt NUMERIC(18,4)
		,wTTLFreezeAmt NUMERIC(18,4)

		--凍M(自己)
		,wIOUFreezeAmt NUMERIC(18,4)
		,wIOUFreezeAmt_OD NUMERIC(18,4)
		
		--凍M(下線)
		,wTTLIOUFreezeAmt NUMERIC(18,4)
		,wTTLIOUFreezeAmt_OD NUMERIC(18,4)

		--個人 未扣凍M 借貸
		,wOutstanding_CAP NUMERIC(18,4)
		,wOutstanding_MTH NUMERIC(18,4)
		,wOutstanding_MASTER NUMERIC(18,4)
		,wOutstanding_CREDIT NUMERIC(18,4)
		,wOutstanding_IOU NUMERIC(18,4)
		,wOutstanding_CIO NUMERIC(18,4)
		,wOutstanding_CH NUMERIC(18,4)
		,wOutstanding_Y NUMERIC(18,4)
		,wOutstanding_Y_loan NUMERIC(18,4)
		,wOutstanding_Y_Store NUMERIC(18,4)
		,wOutstanding_Y_NSettle NUMERIC(18,4)
		,wOutstanding_F NUMERIC(18,4)
		,wOutstanding_F_loan NUMERIC(18,4)
		,wOutstanding_F_Store NUMERIC(18,4)
		,wOutstanding_F_NSettle NUMERIC(18,4)
		,wOutstanding_POKER NUMERIC(18,4)

		--個人 未扣凍M 借貸 -- 未過期
		,wOutstanding_CAP_N NUMERIC(18,4)
		,wOutstanding_MTH_N NUMERIC(18,4)
		,wOutstanding_MASTER_N NUMERIC(18,4)
		,wOutstanding_CREDIT_N NUMERIC(18,4)
		,wOutstanding_IOU_N NUMERIC(18,4)
		,wOutstanding_CIO_N NUMERIC(18,4)
		,wOutstanding_CH_N NUMERIC(18,4)
		,wOutstanding_Y_N NUMERIC(18,4)
		,wOutstanding_Y_N_loan NUMERIC(18,4)
		,wOutstanding_F_N NUMERIC(18,4)
		,wOutstanding_F_N_loan NUMERIC(18,4)
		,wOutstanding_POKER_N NUMERIC(18,4)

		--個人 未扣凍M 借貸 -- 已過期
		,wOutstanding_CAP_OD NUMERIC(18,4)
		,wOutstanding_MTH_OD NUMERIC(18,4)
		,wOutstanding_MASTER_OD NUMERIC(18,4)
		,wOutstanding_CREDIT_OD NUMERIC(18,4)
		,wOutstanding_IOU_OD NUMERIC(18,4)
		,wOutstanding_CIO_OD NUMERIC(18,4)
		,wOutstanding_CH_OD NUMERIC(18,4)
		,wOutstanding_Y_OD NUMERIC(18,4)
		,wOutstanding_Y_OD_loan NUMERIC(18,4)
		,wOutstanding_F_OD NUMERIC(18,4)
		,wOutstanding_F_OD_loan NUMERIC(18,4)
		,wOutstanding_POKER_OD NUMERIC(18,4)

	----------------------------------------------------------------------

		--連下線 總 借貸
		,wTTLOutstanding_CAP NUMERIC(18,4)
		,wTTLOutstanding_MTH NUMERIC(18,4)
		,wTTLOutstanding_MASTER NUMERIC(18,4)
		,wTTLOutstanding_CREDIT NUMERIC(18,4)
		,wTTLOutstanding_IOU NUMERIC(18,4)
		,wTTLOutstanding_CIO NUMERIC(18,4)
		,wTTLOutstanding_CH NUMERIC(18,4)
		,wTTLOutstanding_Y NUMERIC(18,4)
		,wTTLOutstanding_Y_loan NUMERIC(18,4)
		,wTTLOutstanding_Y_Store NUMERIC(18,4)
		,wTTLOutstanding_Y_NSettle NUMERIC(18,4)
		,wTTLOutstanding_F NUMERIC(18,4)
		,wTTLOutstanding_F_loan NUMERIC(18,4)
		,wTTLOutstanding_F_Store NUMERIC(18,4)
		,wTTLOutstanding_F_NSettle NUMERIC(18,4)
		,wTTLOutstanding_POKER NUMERIC(18,4)
	
		--連下線 總 借貸 -- 未過期
		,wTTLOutstanding_CAP_N NUMERIC(18,4)
		,wTTLOutstanding_MTH_N NUMERIC(18,4)
		,wTTLOutstanding_MASTER_N NUMERIC(18,4)
		,wTTLOutstanding_CREDIT_N NUMERIC(18,4)
		,wTTLOutstanding_IOU_N NUMERIC(18,4)
		,wTTLOutstanding_CIO_N NUMERIC(18,4)
		,wTTLOutstanding_CH_N NUMERIC(18,4)
		,wTTLOutstanding_Y_N NUMERIC(18,4)
		,wTTLOutstanding_Y_N_loan NUMERIC(18,4)
		,wTTLOutstanding_F_N NUMERIC(18,4)
		,wTTLOutstanding_F_N_loan NUMERIC(18,4)
		,wTTLOutstanding_POKER_N NUMERIC(18,4)

		--連下線 總 借貸 -- 已過期
		,wTTLOutstanding_CAP_OD NUMERIC(18,4)
		,wTTLOutstanding_MTH_OD NUMERIC(18,4)
		,wTTLOutstanding_MASTER_OD NUMERIC(18,4)
		,wTTLOutstanding_CREDIT_OD NUMERIC(18,4)
		,wTTLOutstanding_IOU_OD NUMERIC(18,4)
		,wTTLOutstanding_CIO_OD NUMERIC(18,4)
		,wTTLOutstanding_CH_OD NUMERIC(18,4)
		,wTTLOutstanding_Y_OD NUMERIC(18,4)
		,wTTLOutstanding_Y_OD_loan NUMERIC(18,4)
		,wTTLOutstanding_F_OD NUMERIC(18,4)
		,wTTLOutstanding_F_OD_loan NUMERIC(18,4)
		,wTTLOutstanding_POKER_OD NUMERIC(18,4)

	----------------------------------------------------------------------

		--連下線 已扣凍M 借貸
		,wRealOutstanding_CAP NUMERIC(18,4)
		,wRealOutstanding_MTH NUMERIC(18,4)
		,wRealOutstanding_MASTER NUMERIC(18,4)
		,wRealOutstanding_CREDIT NUMERIC(18,4)
		,wRealOutstanding_IOU NUMERIC(18,4)
		,wRealOutstanding_CIO NUMERIC(18,4)
		,wRealOutstanding_CH NUMERIC(18,4)
		,wRealOutstanding_Y NUMERIC(18,4)
		,wRealOutstanding_F NUMERIC(18,4)
		,wRealOutstanding_POKER NUMERIC(18,4)
	
		--連下線 已扣凍M 借貸 -- 未過期
		,wRealOutstanding_CAP_N NUMERIC(18,4)
		,wRealOutstanding_MTH_N NUMERIC(18,4)
		,wRealOutstanding_MASTER_N NUMERIC(18,4)
		,wRealOutstanding_CREDIT_N NUMERIC(18,4)
		,wRealOutstanding_IOU_N NUMERIC(18,4)
		,wRealOutstanding_CIO_N NUMERIC(18,4)
		,wRealOutstanding_CH_N NUMERIC(18,4)
		,wRealOutstanding_Y_N NUMERIC(18,4)
		,wRealOutstanding_F_N NUMERIC(18,4)
		,wRealOutstanding_POKER_N NUMERIC(18,4)

		--連下線 已扣凍M 借貸 -- 已過期
		,wRealOutstanding_CAP_OD NUMERIC(18,4)
		,wRealOutstanding_MTH_OD NUMERIC(18,4)
		,wRealOutstanding_MASTER_OD NUMERIC(18,4)
		,wRealOutstanding_CREDIT_OD NUMERIC(18,4)
		,wRealOutstanding_IOU_OD NUMERIC(18,4)
		,wRealOutstanding_CIO_OD NUMERIC(18,4)
		,wRealOutstanding_CH_OD NUMERIC(18,4)
		,wRealOutstanding_Y_OD NUMERIC(18,4)
		,wRealOutstanding_F_OD NUMERIC(18,4)
		,wRealOutstanding_POKER_OD NUMERIC(18,4)

		----------------------------------------------------------------------

		--罰息
		,wIOUPenalty NUMERIC(18,4)
		,wIOUPenalty_Y NUMERIC(18,4)
		,wIOUPenalty_F NUMERIC(18,4)

		,wTTLIOUPenalty NUMERIC(18,4)
		,wTTLIOUPenalty_Y NUMERIC(18,4)
		,wTTLIOUPenalty_F NUMERIC(18,4)

	　　,wIOUPenalty_CH NUMERIC(18,4)
	　　,wTTLIOUPenalty_CH NUMERIC(18,4)
	　　,wIOUPenalty_CH_ExpiryDate DATE

		,wDnLvlAgentCodeIn VARCHAR(14)

		,UNIQUE (wAgentCodeIn ASC,wAgentLevel ASC)
	)


INSERT INTO #AgentSummaryCreditData EXEC [spq].[GetAgentSummaryCredit_UpLvl_V3] @pAgentCodeIn,'N','A','HKD'

--借貸合同
SELECT TOP 1
	@sIOUContractNo = ect.wIOUContractNo
FROM dbo.eCreditTran ect
WHERE ect.wAgentCodeIn = @pAgentCodeIn
AND ect.wStatus = 'O'
ORDER BY ect.wCurDateTime DESC

-- 信貸合同
SELECT
	@sIOUContractNo = ma.wIOUContractNo
FROM dbo.mAgent ma
WHERE wAgentCodeIn = @pAgentCodeIn

-- 股東條件 
IF (SELECT
			SUM(mab.wCapitalAmt + mab.wForeignCapitalAmt)
		FROM dbo.mAgentBal mab
		WHERE mab.wAgentCodeIn = @pAgentCodeIn)
	> 0
BEGIN
SET @sCommissionConditionType = 'SHARE'
END

-- Agent&下線　未過期&過期 Marker數
SELECT
	@sAgentNonExpiredMarkerAmonutHKD = (wOutstanding_CAP_N + wOutstanding_MTH_N + wOutstanding_MASTER_N + wOutstanding_CREDIT_N + wOutstanding_IOU_N + wOutstanding_CIO_N + wOutstanding_CH_N)
   ,@sAgentNonExpiredOperationMarkerAmountHKD = wOutstanding_Y_N
   ,@sAgentNonExpiredOverseaMarkerAmountHKD = wOutstanding_F_N
   ,@sAgentNonExpiredPokerMarkerAmountHKD = wOutstanding_POKER_N
   ,@sAgentExpiredMarkerAmonutHKD = (wOutstanding_CAP_OD + wOutstanding_MTH_OD + wOutstanding_MASTER_OD + wOutstanding_CREDIT_OD + wOutstanding_IOU_OD + wOutstanding_CIO_OD + wOutstanding_CH_OD)
   ,@sAgentExpiredOperationMarkerAmountHKD = wOutstanding_Y_OD
   ,@sAgentExpiredOverseaMarkerAmountHKD = wOutstanding_F_OD
   ,@sAgentExpiredPokerMarkerAmountHKD = wOutstanding_POKER_OD
   ,@sAgentDnNonExpiredMarkerAmonutHKD = wTTLOutstanding_CAP_N + wTTLOutstanding_MTH_N + wTTLOutstanding_MASTER_N + wTTLOutstanding_CREDIT_N + wTTLOutstanding_IOU_N + wTTLOutstanding_CIO_N - @sAgentNonExpiredMarkerAmonutHKD + wOutstanding_CH_N
   ,@sAgentDnNonExpiredOperationMarkerAmountHKD = wTTLOutstanding_Y_N - wOutstanding_Y_N
   ,@sAgentDnNonExpiredOverseaMarkerAmountHKD = wTTLOutstanding_F_N - wOutstanding_F_N
   ,@sAgentDnNonExpiredPokerMarkerAmountHKD = wTTLOutstanding_POKER_N - wOutstanding_POKER_N
   ,@sAgentDnExpiredMarkerAmonutHKD = wTTLOutstanding_CAP_OD + wTTLOutstanding_MTH_OD + wTTLOutstanding_MASTER_OD + wTTLOutstanding_CREDIT_OD + wTTLOutstanding_IOU_OD + wTTLOutstanding_CIO_OD - @sAgentExpiredMarkerAmonutHKD + wOutstanding_CH_OD
   ,@sAgentDnExpiredOperationMarkerAmountHKD = wTTLOutstanding_Y_OD - wOutstanding_Y_OD
   ,@sAgentDnExpiredOverseaMarkerAmountHKD = wTTLOutstanding_F_OD - wOutstanding_F_OD
   ,@sAgentDnExpiredPokerMarkerAmountHKD = wTTLOutstanding_POKER_OD - wOutstanding_POKER_OD
FROM #AgentSummaryCreditData


SELECT
	--目前批額
	@sTotalCreditAmountHKD = SUM((ISNULL(ect.wCreditAmt, 0) + ISNULL(ect.wCapitalAmt, 0) + ISNULL(ect.wMthInterestAmt, 0)
	 + (ISNULL(ect.wCreditCapitalAmt, 0) -ISNULL(ect.wCreditPresetAmt, 0))
	 + ISNULL(ect.wCashLoanAmt, 0) + ISNULL(ect.wMasterCasinoCreditAmt, 0)) * curr.wFxRate),
	--臨時批額
	 @sPresetCreditAmountHKD = SUM(ISNULL(ect.wCreditPresetAmt, 0) * curr.wFxRate)
FROM eCreditTran ect
LEFT JOIN #sCurrLst curr
	ON curr.wCurrCode = ect.wCurrCode
WHERE ect.wAgentCodeIn = @pAgentCodeIn
AND ect.wStatus = 'O'
Group by ect.wAgentCodeIn

SET @sTotalCreditAmountHKD = ISNULL(@sTotalCreditAmountHKD, 0);
SET @sPresetCreditAmountHKD = ISNULL(@sPresetCreditAmountHKD, 0);

--臨時批額
/*SELECT
	@sPresetCreditAmountHKD = SUM(ectp.wCreditCapitalAmt * curr.wFxRate)
FROM eCreditTranPreset ectp
LEFT JOIN #sCurrLst curr
	ON curr.wCurrCode = ectp.wCurrCode
WHERE ectp.wAgentCodeIn = @pAgentCodeIn
AND ectp.wStatus = 'A' */


--上月總轉碼
IF ((SELECT wType FROM dbo.mAgent ma where ma.wAgentCodeIn = @pAgentCodeIn) = 'AGENT')
BEGIN
--get 本戶連下線		
	INSERT 
		#sTmpGrpLevelList (wAgentCodeIn, wLvlAgentCodeIn)
	SELECT 
		mal.wAgentCodeIn, mal.wLvlAgentCodeIn
	FROM 
		dbo.mAgentLevel mal
	WHERE 
		mal.wEffectYearMth <= @sCurYearMth
	AND (
		mal.wExpireYearMth = ''
		OR mal.wExpireYearMth >= @sCurYearMth
		)
	AND 
		mal.wLvlAgentCodeIn = @pAgentCodeIn
	GROUP BY
		mal.wAgentCodeIn, mal.wLvlAgentCodeIn;
	
	WITH cteRolling AS
	(
        SELECT  ( ( mabrm.wRollingAPlayHKD_WithoutInstant + mabrm.wRollingBPlayHKD_WithoutInstant ) - ( mabrm.wEasyBetSettledAPlayHKD_WithoutInstant + mabrm.wEasyBetSettledBPlayHKD_WithoutInstant ) + ( mabrm.wEasyBetAPlayHKD + mabrm.wEasyBetBPlayHKD ) + ( mabrm.wForeignTranHKD ) ) AS wRollingHKD
        FROM    dbo.mAgentBalRollingMonth AS mabrm
                INNER JOIN #sTmpGrpLevelList AS ULL ON ULL.wAgentCodeIn = mabrm.wAgentCodeIn
        WHERE   mabrm.wYearMth = @sLastYearMth
        UNION ALL
        SELECT  otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate AS wRollingHKD
        FROM    opt.eOPTranDtlSection AS otds WITH ( NOLOCK )
                INNER JOIN #sCurrLst AS tcr ON tcr.wCurrCode = otds.wSettleCurrCode
                INNER JOIN #sTmpGrpLevelList AS ULL ON ULL.wAgentCodeIn = otds.wAgentCodeIn
        WHERE   otds.wStatusOperate NOT IN ( '4', '9' )
                AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sLastYearMth
	)
	SELECT @sLastMonthTotalRollingAmountHKD = SUM(ISNULL(r.wRollingHKD, 0))
	FROM cteRolling AS r;

	SET @sLastMonthTotalRollingAmountHKD = ISNULL(@sLastMonthTotalRollingAmountHKD, 0);


END
ELSE
BEGIN
	WITH cteRolling AS
	(
		SELECT ((mabrm.wRollingAPlayHKD_WithoutInstant + mabrm.wRollingBPlayHKD_WithoutInstant) - ( mabrm.wEasyBetSettledAPlayHKD_WithoutInstant + mabrm.wEasyBetSettledBPlayHKD_WithoutInstant ) + ( mabrm.wEasyBetAPlayHKD + mabrm.wEasyBetBPlayHKD ) + (mabrm.wForeignTranHKD) ) AS wRollingHKD
		FROM dbo.mAgentBalRollingMonth AS mabrm
		WHERE mabrm.wYearMth = @sLastYearMth
			  AND mabrm.wAgentCodeIn = @pAgentCodeIn
		UNION ALL
		SELECT otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate AS wRollingHKD
		FROM opt.eOPTranDtlSection AS otds WITH (NOLOCK)
		INNER JOIN #sCurrLst AS tcr
			ON tcr.wCurrCode = otds.wSettleCurrCode
		INNER JOIN dbo.mCompany AS mc
			ON mc.wCompNo = otds.wCompNo
		WHERE otds.wStatusOperate NOT IN ( '4', '9' )
			  AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sLastYearMth
			  AND otds.wAgentCodeIn = @pAgentCodeIn
	)
	SELECT @sLastMonthTotalRollingAmountHKD = SUM(ISNULL(r.wRollingHKD, 0))
	FROM cteRolling AS r;
END

--上月平均Check-in本金
;WITH cteAgentCnt
AS
(SELECT
		rt.wAgentCodeIn
	   ,ISNULL(COUNT(rt.RowID), 0) AS wPlaceInCnt
	FROM eRollTran rt WITH (NOLOCK)
	LEFT JOIN mSettlePeriod msp ON msp.wPeriodCodeIn = rt.wPeriodCodeIn
	WHERE rt.wAgentCodeIn = @pAgentCodeIn
	AND msp.wYear + msp.wMonth = @sLastYearMth
	GROUP BY rt.wAgentCodeIn),
cteRollingKeySum AS
(
	SELECT
		mabrm.wAgentCodeIn,
		SUM(mabrm.wRollingKeyAPlayHKD + mabrm.wRollingKeyBPlayHKD) AS wRollingKeySum
	FROM dbo.mAgentBalRollingMonth mabrm 
	WHERE mabrm.wAgentCodeIn = @pAgentCodeIn
	AND mabrm.wYearMth = @sLastYearMth
	GROUP by mabrm.wAgentCodeIn
)
SELECT
	@sLastMonthAvgCheckInAmountHKD = CASE WHEN (ac.wPlaceInCnt = 0) THEN 0 ELSE rks.wRollingKeySum / ac.wPlaceInCnt END
FROM cteRollingKeySum rks
INNER JOIN cteAgentCnt ac
	ON ac.wAgentCodeIn = rks.wAgentCodeIn

SELECT
	@pAgentCodeIn AS wAgentCodeIn
   ,ISNULL(@sIOUContractNo, '') AS wIOUContractNo
   ,@sCommissionConditionType AS wCommissionConditionType
   ,@sTotalCreditAmountHKD AS wTotalCreditAmountHKD
   ,@sPresetCreditAmountHKD AS wPresetCreditAmountHKD
   ,@sLastMonthTotalRollingAmountHKD AS wLastMonthTotalRollingAmountHKD
   ,@sLastMonthAvgCheckInAmountHKD AS wLastMonthAvgCheckInAmountHKD
   ,@sAgentExpiredMarkerAmonutHKD AS wAgentExpiredMarkerAmonutHKD
   ,@sAgentExpiredOperationMarkerAmountHKD AS wAgentExpiredOperationMarkerAmountHKD
   ,@sAgentExpiredOverseaMarkerAmountHKD AS wAgentExpiredOverseaMarkerAmountHKD
   ,@sAgentExpiredPokerMarkerAmountHKD AS wAgentExpiredPokerMarkerAmountHKD
   ,@sAgentNonExpiredMarkerAmonutHKD AS wAgentNonExpiredMarkerAmonutHKD
   ,@sAgentNonExpiredOperationMarkerAmountHKD AS wAgentNonExpiredOperationMarkerAmountHKD
   ,@sAgentNonExpiredOverseaMarkerAmountHKD AS wAgentNonExpiredOverseaMarkerAmountHKD
   ,@sAgentNonExpiredPokerMarkerAmountHKD AS wAgentNonExpiredPokerMarkerAmountHKD
   ,@sAgentDnNonExpiredMarkerAmonutHKD AS wAgentDnNonExpiredMarkerAmonutHKD
   ,@sAgentDnNonExpiredOperationMarkerAmountHKD AS wAgentDnNonExpiredOperationMarkerAmountHKD
   ,@sAgentDnNonExpiredOverseaMarkerAmountHKD AS wAgentDnNonExpiredOverseaMarkerAmountHKD
   ,@sAgentDnNonExpiredPokerMarkerAmountHKD AS wAgentDnNonExpiredPokerMarkerAmountHKD
   ,@sAgentDnExpiredMarkerAmonutHKD AS wAgentDnExpiredMarkerAmonutHKD
   ,@sAgentDnExpiredOperationMarkerAmountHKD AS wAgentDnExpiredOperationMarkerAmountHKD
   ,@sAgentDnExpiredOverseaMarkerAmountHKD AS wAgentDnExpiredOverseaMarkerAmountHKD
   ,@sAgentDnExpiredPokerMarkerAmountHKD AS wAgentDnExpiredPokerMarkerAmountHKD

IF OBJECT_ID('tempdb..#AgentSummaryCreditData') IS NOT NULL
DROP TABLE #AgentSummaryCreditData
IF OBJECT_ID('tempdb..#sCurrLst') IS NOT NULL
DROP TABLE #sCurrLst;
IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
DROP TABLE #sTmpGrpLevelList;
END;
GO
