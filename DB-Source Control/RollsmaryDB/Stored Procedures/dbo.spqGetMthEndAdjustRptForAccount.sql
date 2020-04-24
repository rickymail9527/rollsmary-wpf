SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetMthEndAdjustRptForAccount] (
	/*
		exec  [dbo].[spqGetMthEndAdjustRptForAccount] '201212', '1,3,'
	*/
	@pYearMth varchar(6)
	,@pParams NVARCHAR(10)
	)
AS
BEGIN
	SET NOCOUNT ON

	/* For edmx 
	DECLARE @sMthEndAdjustRptForAccount Table
	(
		-- 回碼 not match with Rolling card type or 回碼少於萬位  (回碼多於轉碼表)
		CwCName NVARCHAR(30)
		,AgentCode NVARCHAR(20)
		,MwCName NVARCHAR(30)
		,CardCode NVARCHAR(5)
		,wRollTypeCode varchar(5)
		,wRollingBack INT
		,
		-- 月結配置 (月結配置錯誤表)
		--- Complete YearMth > Checking Period
		RowID BIGINT
		,wRollTranNo varchar(14)
		,wDiffAmt NUMERIC(18, 6)
		,wHoldAgentCodeIn varchar(14)
		,wHoldDatetime DATETIME
		,wCompleteDatetime DATETIME
		,wCompleteYear varchar(4)
		,wCompleteMonth varchar(2)
		,wStatus VARCHAR(2)
		,wFxRate NUMERIC(18, 4)
		,wPartialPercentage NUMERIC(5, 2)
		,wShareRolling NUMERIC(18, 6)
		,wIOURolling NUMERIC(18, 6)
		,wCIOURolling NUMERIC(18, 6)
		,wUpdBy BIGINT
		,wUpdDt DATETIME
		,
		--- Checking RollTranDtl YearMth <> Complete YearMth
		wRollYearMth INT
		,wRollDateTime DATETIME
		-- IOU/股/公司U Rolling which have not 日結及月結 
		-- INCLUDE 離場 及 未離場 (STATUS:C, O), (NORMAL-日結, MONTHLY-月結)
		-- eIOUBonus - Status 'A'[未處理], Status 'P'[待處理], 'H'[待付款], 'C'[完成], 'I'[完成轉C]	
		,wCName NVARCHAR(30)
		,wAgentCode NVARCHAR(20)
		,wAgentCode_Old NVARCHAR(20)
		,wCardCode NVARCHAR(5)
		,wCurrCode varchar(3)
		,wStartRollTime DATETIME
		,wLastRollTime DATETIME
		,wRolling NUMERIC(22, 4)
		,wBonusType NVARCHAR(20)
		,wRollStatus NVARCHAR(20)
		,wBonusStatus NVARCHAR(20)
		,wCompNo INT
		,wTranNo varchar(14)
		,wAgentCodeIn varchar(14)
		,wReportType NVARCHAR(50)
		);	   
	Select * from @sMthEndAdjustRptForAccount;return;
*/
	Create table #sMthEndAdjustRptForAccount (
		-- 回碼 not match with Rolling card type or 回碼少於萬位  (回碼多於轉碼表)
		CwCName NVARCHAR(30)
		,AgentCode NVARCHAR(20)
		,MwCName NVARCHAR(30)
		,CardCode NVARCHAR(5)
		--,wRollChipCode varchar(10)
		--,wRollCurrCode NVARCHAR(10)
		,wRollTypeCode varchar(5)
		,wRollingBack INT
		,
		-- 月結配置 (月結配置錯誤表)
		--- Complete YearMth > Checking Period
		RowID BIGINT
		,wRollTranNo varchar(14)
		,wDiffAmt NUMERIC(18, 6)
		,wHoldAgentCodeIn varchar(14)
		,wHoldDatetime DATETIME
		,wCompleteDatetime DATETIME
		,wCompleteYear varchar(4)
		,wCompleteMonth varchar(2)
		,wStatus VARCHAR(2)
		,wFxRate NUMERIC(12,6)
		,wPartialPercentage NUMERIC(5, 2)
		,wShareRolling NUMERIC(18, 6)
		,wIOURolling NUMERIC(18, 6)
		,wCIOURolling NUMERIC(18, 6)
		,wUpdBy BIGINT
		,wUpdDt DATETIME
		,
		--- Checking RollTranDtl YearMth <> Complete YearMth
		wRollYearMth INT
		,wRollDateTime DATETIME
		-- IOU/股/公司U Rolling which have not 日結及月結 
		-- INCLUDE 離場 及 未離場 (STATUS:C, O), (NORMAL-日結, MONTHLY-月結)
		-- eIOUBonus - Status 'A'[未處理], Status 'P'[待處理], 'H'[待付款], 'C'[完成], 'I'[完成轉C]	
		,wCName NVARCHAR(30)
		,wAgentCode NVARCHAR(20)
		,wAgentCode_Old NVARCHAR(20)
		,wCardCode NVARCHAR(5)
		,wCurrCode varchar(3)
		,wStartRollTime DATETIME
		,wLastRollTime DATETIME
		,wRolling NUMERIC(22, 4)
		,wBonusType NVARCHAR(20)
		,wRollStatus NVARCHAR(20)
		,wBonusStatus NVARCHAR(20)
		,wCompNo INT
		,wTranNo varchar(14)
		,wAgentCodeIn varchar(14)
		,wReportType NVARCHAR(50)
		)

	DECLARE @srNotMatchRollingCard VARCHAR(1) = ''
		,@srMthEndSettingDiff VARCHAR(1) = ''

	-------------------------------------------------------------------------------------------------------------
	SELECT @srNotMatchRollingCard = t.item
	FROM (
		SELECT *
		FROM fnSplit(@pParams, ',')
		WHERE item = '1'
		) t

	SELECT @srMthEndSettingDiff = t.item
	FROM (
		SELECT *
		FROM fnSplit(@pParams, ',')
		WHERE item = '3'
		) t

	IF (@srNotMatchRollingCard = '1')
	BEGIN
		-- 回碼 not match with Rolling card type or 回碼少於萬位  (回碼多於轉碼表)
			;
		WITH TmpRollRatioRec
		AS (
			SELECT t.wCompNo
				,t.wAgentCodeIn
				,'' AS wCardCode
				--,t.wChipCode AS wRollChipCode
				--,t.wCurrCode AS wRollCurrCode
				,rr.wRollTypeCode
				,SUM((CASE WHEN rr.wRollRatio < 0 THEN rr.wRollRatio ELSE 0 END)) / 10000 AS wRollingBack
				,SUM((CASE WHEN rr.wRollRatio > 0 THEN rr.wRollRatio ELSE 0 END)) / 10000 AS wRolling
			FROM eRollTranDtl rd
			INNER JOIN eRollTran t
				ON t.wTranNo = rd.wTranNo
			INNER JOIN mSettlePeriod s
				ON s.wPeriodCodeIn = rd.wPeriodCodeIn
			INNER JOIN eRollTranDtlRatio rr
				ON rr.wReferRID = rd.RowID
			WHERE s.wYear + s.wMonth = @pYearMth
			GROUP BY t.wCompNo
				,t.wAgentCodeIn
				--,(CASE WHEN t.wCardCode IN ('R', 'RY') THEN 'RY' ELSE '' END)
				--,t.wChipCode
				--,t.wCurrCode
				,rr.wRollTypeCode
			)
		---
		INSERT INTO #sMthEndAdjustRptForAccount (
			CwCName
			,wAgentCode
			,MwCName
			,wCardCode
			--,wRollChipCode
			--,wRollCurrCode
			,wRollTypeCode
			,wRollingBack
			,wRolling
			,wCompNo
			,wAgentCodeIn
			,wReportType
			)
		SELECT c.wCName
			,m.wAgentCode
			,m.wCName
			,rd1.wCardCode
			--,rd1.wRollChipCode
			--,rd1.wRollCurrCode
			,(CASE WHEN rd1.wRollTypeCode = 'CI' THEN N'公U' WHEN rd1.wRollTypeCode = 'I' THEN 'IOU' WHEN rd1.wRollTypeCode = 'S' THEN N'股本' WHEN rd1.wRollTypeCode = 'C' THEN N'現金' END)
			,rd1.wRollingBack
			,rd1.wRolling
			,c.wCompNo
			,m.wAgentCodeIn
			,'rNotMatchRollingCard'
		FROM TmpRollRatioRec rd1
		INNER JOIN mAgent m
			ON m.wAgentCodeIn = rd1.wAgentCodeIn
		INNER JOIN mCompany c
			ON c.wCompNo = rd1.wCompNo
		LEFT JOIN 
			(SELECT wLineGrp FROM dbo.fnSettleExcludeLineGrp('', @pYearMth, '') WHERE wLineGrp != '') as ex on ex.wLineGrp In (m.wLineGrp, m.wViewGrp)
		WHERE ((rd1.wRollingBack * - 1) > isnull(rd1.wRolling, 0))
			AND ex.wLineGrp is null
		ORDER BY m.wsort1
			,m.wsort2
			,m.wsort3
	END

	IF (@srMthEndSettingDiff = '3')
	BEGIN
		-- 月結配置 (月結配置錯誤表) 
		--- Complete YearMth > Checking Period
		INSERT INTO #sMthEndAdjustRptForAccount (
			RowID
			,wRollTranNo
			,wDiffAmt
			,wHoldAgentCodeIn
			,wHoldDatetime
			,wCompleteDatetime
			,wCompleteYear
			,wCompleteMonth
			,wStatus
			,wCurrCode
			,wFxRate
			,wPartialPercentage
			,wShareRolling
			,wIOURolling
			,wCIOURolling
			,wUpdBy
			,wUpdDt
			,wReportType
			)
		SELECT RowID
			,wRollTranNo
			,wDiffAmt
			,wHoldAgentCodeIn
			,wHoldDatetime
			,wCompleteDatetime
			,wCompleteYear
			,wCompleteMonth
			,wStatus
			,wCurrCode
			,wFxRate
			,wPartialPercentage
			,wShareRolling
			,wIOURolling
			,wCIOURolling
			,wUpdBy
			,wUpdDt
			,'rMthEndSettingDiff_A_CBC'
		FROM eIOUBonus
		WHERE isnull(wCompleteYear, '') + isnull(wCompleteMonth, '') > @pYearMth
			--- Checking RollTranDtl YearMth <> Complete YearMth
			;

		WITH TmpRoll
		AS (
			SELECT wTranNo
				,max(wRollDateTime) AS wRollDateTime
				,max(wYear + wMonth) AS wRollYearMth
				,sum(wRolling) AS wTotRoll
			FROM eRollTranDtl
			WHERE wTranNo IN (
					SELECT wRollTranNo
					FROM eIOUBonus
					)
				AND wYear + wMonth >= @pYearMth
			GROUP BY wTranNo
			)
		INSERT INTO #sMthEndAdjustRptForAccount (
			wRollYearMth
			,wRollDateTime
			,RowID
			,wRollTranNo
			,wDiffAmt
			,wHoldAgentCodeIn
			,wHoldDatetime
			,wCompleteDatetime
			,wCompleteYear
			,wCompleteMonth
			,wStatus
			,wCurrCode
			,wFxRate
			,wPartialPercentage
			,wShareRolling
			,wIOURolling
			,wCIOURolling
			,wUpdBy
			,wUpdDt
			,wReportType
			)
		SELECT r.wRollYearMth
			,r.wRollDateTime
			,b.*
			,'rMthEndSettingDiff_A_CNC'
		FROM TmpRoll r
		LEFT JOIN eIOUBonus b
			ON b.wRollTranNo = r.wTranNo
		WHERE isnull(b.wCompleteYear, '') + isnull(b.wCompleteMonth, '') != ''
			AND wCompleteYear + wCompleteMonth <> r.wRollYearMth
			-- IOU/股/公司U Rolling which have not 日結及月結 
			-- INCLUDE 離場 及 未離場 (STATUS:C, O), (NORMAL-日結, MONTHLY-月結)
			-- eIOUBonus - Status 'A'[未處理], Status 'P'[待處理], 'H'[待付款], 'C'[完成], 'I'[完成轉C]
			-- *** Need to Handle Status='P' because 待處理 will keep the Agent Commission base on BonusRate
			---
			;

		WITH TmpIOUBonus
		AS (
			SELECT b.wRollTranNo
				,b.wHoldAgentCodeIn
				,b.wStatus
				,b.wPartialPercentage
				,b.wDiffAmt
			FROM eIOUBonus b
			LEFT JOIN eRollTran rt
				ON rt.wTranNo = b.wRollTranNo
			WHERE (b.wStatus NOT IN ('C', 'I'))
			)
		INSERT INTO #sMthEndAdjustRptForAccount (
			wCName
			,wAgentCode
			,wAgentCode_Old
			,wCardCode
			,wCurrCode
			,wStartRollTime
			,wLastRollTime
			,wRolling
			,wBonusType
			,wRollStatus
			,wPartialPercentage
			,wBonusStatus
			,wCompNo
			,wTranNo
			,wAgentCodeIn
			,wReportType
			)
		SELECT c.wCName
			,m.wAgentCode
			,m.wAgentCode_Old
			,rt.wCardCode
			,rt.wCurrCode
			,MIN(rd.wRollDateTime) AS wStartRollTime
			,MAX(rd.wRollDateTime) AS wLastRollTime
			,SUM(rr.wRollInput) AS wRolling
			,(CASE WHEN rt.wCardCode LIKE '%Z%' THEN N'月結' ELSE N'日結' END) AS wBonusType
			,rt.wStatus AS wRollStatus
			,ib.wPartialPercentage
			,ib.wStatus AS wBonusStatus
			,rt.wCompNo
			,rt.wTranNo
			,rt.wAgentCodeIn
			,'rMthEndSettingDiff_A_NCI'
		FROM eRollTranDtl rd
		INNER JOIN eRollTran rt
			ON rt.wTranNo = rd.wTranNo
		INNER JOIN eRollTranDtlRatio rr
			ON rr.wReferRID = rd.RowID
		LEFT JOIN TmpIOUBonus ib
			ON ib.wRollTranNo = rt.wTranNo
		LEFT JOIN mAgent m
			ON m.wAgentCodeIn = rt.wAgentCodeIn
		LEFT JOIN mCompany c
			ON c.wCompNo = rt.wCompNo
		WHERE rd.wYear + rd.wMonth = @pYearMth --And rr.wRollTypeCode != 'C'
			AND (
				(
					rt.wStatus = 'O'
					AND rr.wRollTypeCode != 'C'
					)
				OR ib.wRollTranNo IS NOT NULL
				)
		GROUP BY rt.wCompNo
			,c.wCName
			,rt.wTranNo
			,rt.wAgentCodeIn
			,m.wAgentCode
			,m.wAgentCode_Old
			,rt.wCardCode
			,rt.wCurrCode
			,rt.wStatus
			,ib.wPartialPercentage
			,ib.wStatus
		HAVING SUM(rr.wRollRatio) <> 0
	END

	SELECT *
	FROM #sMthEndAdjustRptForAccount

	IF OBJECT_ID('tempdb..#sMthEndAdjustRptForAccount') IS NOT NULL
		DROP TABLE #sMthEndAdjustRptForAccount

END




GO
