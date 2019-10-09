SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetMthEndAdjustRptForIT] (
	/*
	exec  [dbo].[spqGetMthEndAdjustRptForIT] '201302', '1,2,3,4'

*/
	@pYearMth varchar(6)
	,@pParams NVARCHAR(10)
	)
AS
BEGIN
	SET NOCOUNT ON

	/* For edmx 
	DECLARE @sMthEndAdjustRptForIT Table
	(
		-- RollTranDtl not match with RollTranRatio (轉碼比例錯誤表)
		wAgentCode NVARCHAR(20)
		,wCompNo INT
		,wCName NVARCHAR(30)
		,wTranNo varchar(14)
		,wDate DATETIME
		,wShift NVARCHAR(1)
		,wPeriodCodeIn varchar(14)
		,RowID BIGINT
		,wRolling NUMERIC(22, 4)
		,wRollRatio INT
		,wSetType NVARCHAR(5)
		,wRemark NVARCHAR(100)
		,
		-- Rolling different with adjustment (轉碼月轉換錯誤表)
		wAgentCodeIn varchar(14)
		,wCurrCode varchar(3)
		,wRolling_Shift123 INT
		,wRolling_Shift4_AdjPos INT
		,wRolling_Shift4_AdjNeg INT
		,wToCashBonus_Shift4_AdjPos INT
		,wToCashBonus_Shift4_AdjNeg INT
		,
		-- 月結配置 (月結配置錯誤表)
		-- (有轉C, 但變左zero)        /      -- (有轉C, 但RollTranDtl 無轉C Record)
		wAgentCode_Display NVARCHAR(30)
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
		--- Z Card Rolling but have not input related IOU 
		wCageCodeIn varchar(14)
		,wSeqNo INT
		,wRollDateTime DATETIME
		,wCashType NVARCHAR(5)
		,wDailyBal NUMERIC(22, 4)
		,wMthBal NUMERIC(22, 4)
		,wPrtPage INT
		,wPrtRow INT
		,wRollTranBal NUMERIC(22, 4)
		,wIOURefNo varchar(15)
		,wSettleInstantTranNo varchar(14)
		,wYear varchar(4)
		,wMonth varchar(2)
		,wCageDailyBal NUMERIC(22, 4)
		,wCageMthBal NUMERIC(22, 4)
		,
		-- Rolling without AgentLevel Setting or Settlement Setting
		rRollAgent NVARCHAR(18)
		,wTotRoll INT
		,rLevelAgent NVARCHAR(18)
		,wSettleAgent NVARCHAR(18)
		,wReportType NVARCHAR(50)
		);	   
	Select * from @sMthEndAdjustRptForIT;return;
*/
	Create table #sMthEndAdjustRptForIT (
		-- RollTranDtl not match with RollTranRatio (轉碼比例錯誤表)
		wAgentCode NVARCHAR(20)
		,wCompNo INT
		,wCName NVARCHAR(30)
		,wTranNo varchar(14)
		,wDate DATETIME
		,wShift VARCHAR(1)
		,wPeriodCodeIn varchar(14)
		,RowID BIGINT
		,wRolling NUMERIC(22, 4)
		,wRollRatio INT
		,wSetType VARCHAR(5)
		,wRemark NVARCHAR(100)
		,
		-- Rolling different with adjustment (轉碼月轉換錯誤表)
		wAgentCodeIn varchar(14)
		,wCurrCode varchar(3)
		,wRolling_Shift123 INT
		,wRolling_Shift4_AdjPos INT
		,wRolling_Shift4_AdjNeg INT
		,wToCashBonus_Shift4_AdjPos INT
		,wToCashBonus_Shift4_AdjNeg INT
		,
		-- 月結配置 (月結配置錯誤表)
		-- (有轉C, 但變左zero)        /      -- (有轉C, 但RollTranDtl 無轉C Record)
		wAgentCode_Display NVARCHAR(30)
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
		,wUpdDt DATETIME2(7)
		,
		--- Z Card Rolling but have not input related IOU 
		wCageCodeIn varchar(14)
		,wSeqNo INT
		,wRollDateTime DATETIME
		,wCashType VARCHAR(5)
		,wDailyBal NUMERIC(22, 4)
		,wMthBal NUMERIC(22, 4)
		,wPrtPage INT
		,wPrtRow INT
		,wRollTranBal NUMERIC(22, 4)
		,wIOURefNo varchar(15)
		,wSettleInstantTranNo varchar(14)
		,wYear varchar(4)
		,wMonth varchar(2)
		,wCageDailyBal NUMERIC(22, 4)
		,wCageMthBal NUMERIC(22, 4)
		,
		-- Rolling without AgentLevel Setting or Settlement Setting
		rRollAgent NVARCHAR(18)
		,wTotRoll INT
		,rLevelAgent NVARCHAR(18)
		,wSettleAgent NVARCHAR(18)
		,wReportType NVARCHAR(50)
		)

	DECLARE @srRollTranRatioDiff VARCHAR(1) = ''
		,@srRollDiffWithAdjustment VARCHAR(1) = ''
		,@srMthEndSettingDiff VARCHAR(1) = ''
		,@srRollWithoutAgLevelOrSettleSetting VARCHAR(1) = ''

	-------------------------------------------------------------------------------------------------------------
	SELECT @srRollTranRatioDiff = t.item
	FROM (
		SELECT *
		FROM fnSplit(@pParams, ',')
		WHERE item = '1'
		) t

	SELECT @srRollDiffWithAdjustment = t.item
	FROM (
		SELECT *
		FROM fnSplit(@pParams, ',')
		WHERE item = '2'
		) t

	SELECT @srMthEndSettingDiff = t.item
	FROM (
		SELECT *
		FROM fnSplit(@pParams, ',')
		WHERE item = '3'
		) t

	SELECT @srRollWithoutAgLevelOrSettleSetting = t.item
	FROM (
		SELECT *
		FROM fnSplit(@pParams, ',')
		WHERE item = '4'
		) t

	IF (@srRollTranRatioDiff = '1')
	BEGIN
		-- RollTranDtl not match with RollTranRatio (轉碼比例錯誤表)
			;

		WITH TmpRollRatio
		AS (
			SELECT wReferRID
				,SUM(rr.wRollRatio) AS wRollRatio
			FROM eRollTranDtlRatio rr
			LEFT JOIN eRollTranDtl t
				ON t.RowID = rr.wReferRID
			LEFT JOIN dbo.mSettlePeriod sp ON t.wPeriodCodeIn = sp.wPeriodCodeIn
			WHERE --dbo.fnGetPeriodCodeInYearMth(t.wPeriodCodein, 'N','N') = @pYearMth
				sp.wYear + sp.wMonth = @pYearMth
			GROUP BY wReferRID
			)
		INSERT INTO #sMthEndAdjustRptForIT (
			wAgentCode
			,wCompNo
			,wCName
			,wTranNo
			,wDate
			,wShift
			,wPeriodCodeIn
			,RowID
			,wRolling
			,wRollRatio
			,wSetType
			,wRemark
			,wReportType
			)
		SELECT m.wAgentCode
			,rd.wCompNo
			,c.wCName
			,rd.wTranNo
			,rd.wDate
			,rd.wShift
			,rd.wPeriodCodeIn
			,rd.RowID
			,rd.wRolling
			,rr.wRollRatio
			,rd.wSetType
			,rd.wRemark
			,'rRollTranRatioDiff'
		FROM eRollTranDtl rd
		LEFT JOIN TmpRollRatio rr
			ON rd.RowID = rr.wReferRID
		LEFT JOIN eRollTran rt
			ON rt.wTranNo = rd.wTranNo
		INNER JOIN mAgent m
			ON m.wAgentCodeIn = rt.wAgentCodeIn
		LEFT JOIN mCompany c
			ON c.wCompNo = rd.wCompNo			
		WHERE --dbo.fnGetPeriodCodeInYearMth(rd.wPeriodCodein, 'N','N') = @pYearMth
			rd.wYear + rd.wMonth = @pYearMth
			AND isnull(rd.wRolling, 0) <> isnull(rr.wRollRatio, 0)
	END

	IF (@srRollDiffWithAdjustment = '2')
	BEGIN
		-- Rolling different with adjustment (轉碼月轉換錯誤表)
		-- if wShift=4 and wSeqNo=1 is 轉碼月轉換
		-- if wShift=4 and wSeqNo!=1 is 日結M轉C, and skip all 'Z' Card because 月結M have not process 轉碼月轉換
		/*  1: wRolling_Shift4_AdjPos = (rd1.wRolling_Shift4_AdjNeg * -1)
		2: wToCashBonus_AdjPos = (wToCashBonus_AdjNeg * -1)
		3: if wRolling_Shift4_AdjPos <> 0 or wToCashBonus_AdjPos<>0, then (wRolling_Shift4_AdjPos+wToCashBonus_AdjPos) <> wRolling_Shift123
	*/
		-- 轉碼月轉換
			;

		WITH TmpAdjRec
		AS (
			SELECT t.wCompNo
				,t.wAgentCodeIn
				,t.wCurrCode
				,SUM((CASE WHEN rd.wRolling > 0 THEN rd.wRolling ELSE 0 END)) AS wRolling_Shift4_AdjPos
				,SUM((CASE WHEN rd.wRolling < 0 THEN rd.wRolling ELSE 0 END)) AS wRolling_Shift4_AdjNeg
			FROM eRollTranDtl rd
			INNER JOIN eRollTran t
				ON t.wTranNo = rd.wTranNo
			INNER JOIN mSettlePeriod s
				ON s.wPeriodCodeIn = rd.wPeriodCodeIn
			WHERE (
					rd.wShift = 4
					AND rd.wSeqNo = 1
					)
				AND s.wYear + s.wMonth = @pYearMth
			GROUP BY t.wCompNo
				,t.wAgentCodeIn
				,t.wCurrCode
			)
			-- Rolling Record not include Z card and 日結 RollTran
			,TmpRollRec
		AS (
			SELECT t.wCompNo
				,t.wAgentCodeIn
				,t.wCurrCode
				,SUM((CASE WHEN rd.wShift <> 4 THEN rd.wRolling ELSE 0 END)) AS wRolling_Shift123
				,SUM((
						CASE WHEN rd.wShift = 4
								AND rd.wSeqNo != 1
								AND rd.wRolling > 0 THEN rd.wRolling ELSE 0 END
						)) AS wToCashBonus_Shift4_AdjPos
				,SUM((
						CASE WHEN rd.wShift = 4
								AND rd.wSeqNo != 1
								AND rd.wRolling < 0 THEN rd.wRolling ELSE 0 END
						)) AS wToCashBonus_Shift4_AdjNeg
			FROM eRollTranDtl rd
			INNER JOIN eRollTran t
				ON t.wTranNo = rd.wTranNo
			INNER JOIN mSettlePeriod s
				ON s.wPeriodCodeIn = rd.wPeriodCodeIn
			WHERE (
					rd.wShift <> 4
					OR (
						rd.wShift = 4
						AND rd.wSeqNo != 1
						)
					)
				AND t.wCardCode NOT LIKE N'%Z%'
				AND s.wYear + s.wMonth = @pYearMth
			GROUP BY t.wCompNo
				,t.wAgentCodeIn
				,t.wCurrCode
			)
		---
		INSERT INTO #sMthEndAdjustRptForIT (
			wCName
			,wAgentCode
			,wAgentCodeIn
			,wCurrCode
			,wCompNo
			,wRolling_Shift123
			,wRolling_Shift4_AdjPos
			,wRolling_Shift4_AdjNeg
			,wToCashBonus_Shift4_AdjPos
			,wToCashBonus_Shift4_AdjNeg
			,wReportType
			)
		SELECT c.wCName
			,m.wAgentCode
			,m.wAgentCodeIn
			,rd1.wCurrCode
			,rd1.wCompNo
			,rd3.wRolling_Shift123
			,rd1.wRolling_Shift4_AdjPos
			,rd1.wRolling_Shift4_AdjNeg
			,rd3.wToCashBonus_Shift4_AdjPos
			,rd3.wToCashBonus_Shift4_AdjNeg
			,'rRollDiffWithAdjustment'
		FROM TmpAdjRec rd1
		INNER JOIN TmpRollRec rd3
			ON rd3.wCompNo = rd1.wCompNo
				AND rd3.wAgentCodeIn = rd1.wAgentCodeIn
				AND rd3.wCurrCode = rd1.wCurrCode
		INNER JOIN mAgent m
			ON m.wAgentCodeIn = rd1.wAgentCodeIn
		LEFT JOIN mCompany c
			ON c.wCompNo = rd1.wCompNo
		WHERE rd1.wRolling_Shift4_AdjPos <> (rd1.wRolling_Shift4_AdjNeg * - 1)
			OR wToCashBonus_Shift4_AdjPos <> (wToCashBonus_Shift4_AdjNeg * - 1)
			OR (
				(
					rd1.wRolling_Shift4_AdjPos <> 0
					OR rd3.wToCashBonus_Shift4_AdjPos <> 0
					)
				AND (rd1.wRolling_Shift4_AdjPos + rd3.wToCashBonus_Shift4_AdjPos) <> rd3.wRolling_Shift123
				)
		ORDER BY m.wsort1
			,m.wsort2
			,m.wsort3
	END

	IF (@srMthEndSettingDiff = '3')
	BEGIN
		-- 月結配置 (月結配置錯誤表) 
		-- (有轉C, 但變左zero)
		INSERT INTO #sMthEndAdjustRptForIT (
			wAgentCode_Display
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
		SELECT m.wAgentCode_Display
			, b.RowID,
             b.wRollTranNo,
             b.wDiffAmt,
             b.wHoldAgentCodeIn,
             b.wHoldDatetime,
             b.wCompleteDatetime,
             b.wCompleteYear,
             b.wCompleteMonth,
             b.wStatus,
			 b.wCurrCode,
             b.wFxRate,
             b.wPartialPercentage,
             b.wShareRolling,
             b.wIOURolling,
             b.wCIOURolling,
             b.wUpdBy,
             b.wUpdDt,            
           --  b.wMIOURolling
			'rMthEndSettingDiff_IT_CTZ'
		FROM eIOUBonus b
		INNER JOIN eRollTranDtl rtd
			ON b.wRollTranNo = rtd.wTranNo
		LEFT JOIN mAgent m
			ON m.wAgentCodeIn = rtd.wAgentCodeIn
		WHERE rtd.wShift = 4
			AND rtd.wYear + wMonth = @pYearMth
			AND (ISNULL(rtd.wRolling, 0) = 0)
			AND b.wStatus = 'I'

		-- (有轉C, 但RollTranDtl 無轉C Record)
		INSERT INTO #sMthEndAdjustRptForIT (
			wAgentCode_Display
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
		SELECT m.wAgentCode_Display
			, b.RowID,
             b.wRollTranNo,
             b.wDiffAmt,
             b.wHoldAgentCodeIn,
             b.wHoldDatetime,
             b.wCompleteDatetime,
             b.wCompleteYear,
             b.wCompleteMonth,
			 b.wCurrCode,
             b.wFxRate,
             b.wStatus,
             b.wPartialPercentage,
             b.wShareRolling,
             b.wIOURolling,
             b.wCIOURolling,
             b.wUpdBy,
             b.wUpdDt,
             
            -- b.wMIOURolling
			'rMthEndSettingDiff_IT_CNC'
		FROM eIOUBonus b
		LEFT JOIN eRollTranDtl rtd
			ON b.wRollTranNo = rtd.wTranNo
				AND rtd.wShift = 4
				AND rtd.wYear + wMonth = @pYearMth
		LEFT JOIN mAgent m
			ON m.wAgentCodeIn = rtd.wAgentCodeIn
		WHERE b.wCompleteYear + b.wCompleteMonth = @pYearMth
			AND b.wStatus = 'I'
			AND rtd.RowID IS NULL

		--- Z Card Rolling but have not input related IOU 
		INSERT INTO #sMthEndAdjustRptForIT (
			RowID
			,wCompNo
			,wCageCodeIn
			,wTranNo
			,wSeqNo
			,wDate
			,wShift
			,wPeriodCodeIn
			,wRollDateTime
			,wCashType
			,wRolling
			,wDailyBal
			,wMthBal
			,wRemark
			,wSetType
			,wUpdBy
			,wUpdDt
			,wPrtPage
			,wPrtRow
			,wRollTranBal
			,wIOURefNo
			,wSettleInstantTranNo
			,wYear
			,wMonth
			,wAgentCodeIn
			,wCageDailyBal
			,wCageMthBal
			,wReportType
			)
		SELECT rd.RowID
			,wCompNo
			,wCageCodeIn
			,rd.wTranNo
			,wSeqNo
			,wDate
			,wShift
			,wPeriodCodeIn
			,wRollDateTime
			,wCashType
			,wRolling
			,wDailyBal
			,wMthBal
			,wRemark
			,wSetType
			,wUpdBy
			,wUpdDt
			,wPrtPage
			,wPrtRow
			,wRollTranBal
			,ertdi.wIOURefNo
			,wSettleInstantTranNo
			,wYear
			,wMonth
			,wAgentCodeIn
			,wCageDailyBal
			,wCageMthBal
			,'rMthEndSettingDiff_IT_ZCR'
		FROM  eRollTranDtl rd
			left JOIN dbo.eRollTranDtlIOU ertdi ON rd.RowID=ertdi.wReferRID
		WHERE rd.wTranNo IN (
				SELECT rd.wTranNo
				FROM  eRollTranDtl rd 
				left JOIN eRollTranDtlIOU ertdi ON rd.RowID=ertdi.wReferRID
				INNER JOIN eRollTran r
					ON r.wTranNo = rd.wTranNo
				WHERE rd.wYear + wMonth = @pYearMth
					AND r.wCardCode = 'Z'
					AND isnull(ertdi.wIOURefNo, '') = ''
				)
	END

	IF (@srRollWithoutAgLevelOrSettleSetting = '4')
	BEGIN
		-- Rolling without AgentLevel Setting or Settlement Setting
			;

		WITH TmpRollAgent
		AS (
			SELECT rt.wAgentCodeIn
				,sum(rd.wRolling) AS wTotRoll
			FROM eRollTranDtl rd
			INNER JOIN eRollTran rt
				ON rt.wTranNo = rd.wTranNo
			WHERE rd.wYear + wMonth = @pYearMth
			GROUP BY rt.wAgentCodeIn
			HAVING sum(rd.wRolling) <> 0
			)
			,TmpAgentLevel
		AS (
			SELECT wAgentCodeIn
			FROM mAgentLevel
			WHERE wEffectYearMth <= @pYearMth
				AND (
					wExpireYearMth = ''
					OR wExpireYearMth >= @pYearMth
					)
			)
			,TmpSettleSet
		AS (
			SELECT wAgentCodeIn
			FROM eSettleItemSet
			WHERE wEffectYearMth <= @pYearMth
				AND (
					wExpireYearMth = ''
					OR wExpireYearMth >= @pYearMth
					)
			)
		INSERT INTO #sMthEndAdjustRptForIT (
			rRollAgent
			,wAgentCode
			,wTotRoll
			,rLevelAgent
			,wSettleAgent
			,wReportType
			)
		SELECT a.wAgentCodeIn AS rRollAgent
			,m.wAgentCode
			,a.wTotRoll
			,v.wAgentCodeIn AS rLevelAgent
			,s.wAgentCodeIn AS wSettleAgent
			,'rRollWithoutAgLevelOrSettleSetting'
		FROM TmpRollAgent a
		LEFT JOIN TmpAgentLevel v
			ON v.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN TmpSettleSet s
			ON s.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN mAgent m
			ON m.wAgentCodeIn = a.wAgentCodeIn
		WHERE v.wAgentCodeIn IS NULL
			OR s.wAgentCodeIn IS NULL
	END

	SELECT *
	FROM #sMthEndAdjustRptForIT

	IF OBJECT_ID('tempdb..#sMthEndAdjustRptForIT') IS NOT NULL
		DROP TABLE #sMthEndAdjustRptForIT

END






GO
