SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMthEndAdjustForAct] (
	/*
	exec  [spq].[GetRptMthEndAdjustForAct] '201212', '1,3,'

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
		,wBonusType VARCHAR(20)
		,wRollStatus VARCHAR(20)
		,wBonusStatus VARCHAR(20)
		,wCompNo INT
		,wTranNo varchar(14)
		,wAgentCodeIn varchar(14)
		,wReportType VARCHAR(50)
		)

	DECLARE @srNotMatchRollingCard VARCHAR(1) = ''
		,@srMthEndSettingDiff VARCHAR(1) = ''

	-------------------------------------------------------------------------------------------------------------
	SELECT @srNotMatchRollingCard = t.item
	FROM (
		SELECT *
		FROM dbo.fnSplit(@pParams, ',')
		WHERE item = '1'
		) t

	SELECT @srMthEndSettingDiff = t.item
	FROM (
		SELECT *
		FROM dbo.fnSplit(@pParams, ',')
		WHERE item = '3'
		) t

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);


		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	DECLARE @sYear VARCHAR(4)
	DECLARE @sMonth VARCHAR(2)

	SELECT @sYear = LEFT(@pYearMth ,4)
	SELECT @sMonth = RIGHT(@pYearMth, 2)

	IF (@srNotMatchRollingCard = '1')
	BEGIN
		-- 回碼 not match with Rolling card type or 回碼少於萬位  (回碼多於轉碼表)
			;

		WITH cteAllRollTran AS
		(
			Select RowID, wCompNo, wAgentCodeIn, wTranNo, wCardCode from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wCompNo, wAgentCodeIn, wTranNo, wCardCode from dbo.eRollTran WITH (nolock)
		), cteAllRollTranDtl AS
		(
			Select RowID, wTranNo, wPeriodCodeIn, wCageCodeIn from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wTranNo, wPeriodCodeIn, wCageCodeIn from dbo.eRollTranDtl WITH (nolock)
		), cteAllRollTranDtlRatio AS (
		     SELECT ertdr.wRollTypeCode, ertdr.wReferRID, ertdr.wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr
		     UNION ALL
		     SELECT vrtdr.wRollTypeCode, vrtdr.wReferRID, vrtdr.wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
	     ), TmpRollRatioRec
		AS (
			SELECT t.wCompNo
				,t.wAgentCodeIn
				,(CASE WHEN t.wCardCode IN ('R', 'RY') THEN 'RY' ELSE '' END) AS wCardCode
				,rr.wRollTypeCode
				,SUM((CASE WHEN rr.wRollRatio < 0 THEN rr.wRollRatio ELSE 0 END)) / 10000 AS wRollingBack
				,SUM((CASE WHEN rr.wRollRatio > 0 THEN rr.wRollRatio ELSE 0 END)) / 10000 AS wRolling
			FROM cteAllRollTranDtl rd
			INNER JOIN cteAllRollTran t
				ON t.wTranNo = rd.wTranNo
			INNER JOIN dbo.mSettlePeriod s
				ON s.wPeriodCodeIn = rd.wPeriodCodeIn
					AND s.wCageCodeIn = rd.wCageCodeIn
			INNER JOIN cteAllRollTranDtlRatio rr
				ON rr.wReferRID = rd.RowID
			WHERE s.wYear = @sYear
				AND s.wMonth = @sMonth
			GROUP BY t.wCompNo
				,t.wAgentCodeIn
				,(CASE WHEN t.wCardCode IN ('R', 'RY') THEN 'RY' ELSE '' END)
				,rr.wRollTypeCode
			)
		---
		INSERT INTO #sMthEndAdjustRptForAccount (
			CwCName
			,wAgentCode
			,MwCName
			,wCardCode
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
			,(CASE WHEN rd1.wRollTypeCode = 'CI' THEN N'公U' WHEN rd1.wRollTypeCode = 'I' THEN 'IOU' WHEN rd1.wRollTypeCode = 'S' THEN N'股本' WHEN rd1.wRollTypeCode = 'C' THEN N'現金' END)
			,rd1.wRollingBack
			,rd1.wRolling
			,c.wCompNo
			,m.wAgentCodeIn
			,'rNotMatchRollingCard'
		FROM TmpRollRatioRec rd1
		INNER JOIN dbo.mAgent m
			ON m.wAgentCodeIn = rd1.wAgentCodeIn
		INNER JOIN dbo.mCompany c
			ON c.wCompNo = rd1.wCompNo
		WHERE ((rd1.wRollingBack * - 1) > isnull(rd1.wRolling, 0))
			AND m.wLineGrp NOT IN (
				SELECT wLineGrp
				FROM dbo.fnSettleExcludeLineGrp('', @pYearMth, '')
				WHERE wLineGrp != ''
				)
		ORDER BY m.wSort1
			,m.wSort2
			,m.wSort3
	END

	IF (@srMthEndSettingDiff = '3')
	BEGIN
		-- 月結配置 (月結配置錯誤表) 
		--- Complete YearMth > Checking Period
		WITH cteAllIOUBonus AS (
			 SELECT
				RowID, wRollTranNo, wDiffAmt, wHoldAgentCodeIn, wHoldDatetime, wCompleteDatetime, wCompleteYear, wCompleteMonth, wStatus, wCurrCode, wFxRate,
				wPartialPercentage, wShareRolling, wIOURolling, wCIOURolling, wUpdBy, wUpdDt
			 FROM dbo.eIOUBonus AS eib
			 UNION ALL
			 SELECT
				RowID, wRollTranNo, wDiffAmt, wHoldAgentCodeIn, wHoldDatetime, wCompleteDatetime, wCompleteYear, wCompleteMonth, wStatus, wCurrCode, wFxRate,
				wPartialPercentage, wShareRolling, wIOURolling, wCIOURolling, wUpdBy, wUpdDt
			 FROM arch.vwIOUBonus AS vib
	     )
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
		SELECT cteAllIOUBonus.RowID
			,cteAllIOUBonus.wRollTranNo
			,cteAllIOUBonus.wDiffAmt
			,cteAllIOUBonus.wHoldAgentCodeIn
			,cteAllIOUBonus.wHoldDatetime
			,cteAllIOUBonus.wCompleteDatetime
			,cteAllIOUBonus.wCompleteYear
			,cteAllIOUBonus.wCompleteMonth
			,cteAllIOUBonus.wStatus
			,cteAllIOUBonus.wCurrCode
			,cteAllIOUBonus.wFxRate
			,cteAllIOUBonus.wPartialPercentage
			,cteAllIOUBonus.wShareRolling
			,cteAllIOUBonus.wIOURolling
			,cteAllIOUBonus.wCIOURolling
			,cteAllIOUBonus.wUpdBy
			,cteAllIOUBonus.wUpdDt
			,'rMthEndSettingDiff_A_CBC'
		FROM cteAllIOUBonus
		WHERE isnull(cteAllIOUBonus.wCompleteYear, '') + isnull(cteAllIOUBonus.wCompleteMonth, '') > @pYearMth
			--- Checking RollTranDtl YearMth <> Complete YearMth
			;

		WITH cteAllRollTranDtl AS
		(
			Select RowID, wTranNo, wRollDateTime, wRolling, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wTranNo, wRollDateTime, wRolling, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
		), cteAllIOUBonus AS (
			 SELECT
				RowID, wRollTranNo, wDiffAmt, wHoldAgentCodeIn, wHoldDatetime, wCompleteDatetime, wCompleteYear, wCompleteMonth, wStatus, wCurrCode, wFxRate,
				wPartialPercentage, wShareRolling, wIOURolling, wCIOURolling, wUpdBy, wUpdDt
			 FROM dbo.eIOUBonus AS eib
			 UNION ALL
			 SELECT
				RowID, wRollTranNo, wDiffAmt, wHoldAgentCodeIn, wHoldDatetime, wCompleteDatetime, wCompleteYear, wCompleteMonth, wStatus, wCurrCode, wFxRate,
				wPartialPercentage, wShareRolling, wIOURolling, wCIOURolling, wUpdBy, wUpdDt
			 FROM arch.vwIOUBonus AS vib
	     ), TmpRoll
		AS (
			SELECT cteAllRollTranDtl.wTranNo
				,max(cteAllRollTranDtl.wRollDateTime) AS wRollDateTime
				,max(cteAllRollTranDtl.wYear + cteAllRollTranDtl.wMonth) AS wRollYearMth
				,sum(cteAllRollTranDtl.wRolling) AS wTotRoll
			FROM cteAllRollTranDtl
			WHERE cteAllRollTranDtl.wTranNo IN (
					SELECT cteAllIOUBonus.wRollTranNo
					FROM cteAllIOUBonus
					)
			AND (
					cteAllRollTranDtl.wYear > @sYear
					OR (
						cteAllRollTranDtl.wYear = @sYear
						AND cteAllRollTranDtl.wMonth >= @sMonth
						)
					)
			GROUP BY cteAllRollTranDtl.wTranNo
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
			,b.RowID
			,b.wRollTranNo
			,b.wDiffAmt
			,b.wHoldAgentCodeIn
			,b.wHoldDatetime
			,b.wCompleteDatetime
			,b.wCompleteYear
			,b.wCompleteMonth
			,b.wStatus
			,b.wCurrCode
			,b.wFxRate
			,b.wPartialPercentage
			,b.wShareRolling
			,b.wIOURolling
			,b.wCIOURolling
			,b.wUpdBy
			,b.wUpdDt
			,'rMthEndSettingDiff_A_CNC'
		FROM TmpRoll r
		LEFT JOIN cteAllIOUBonus b
			ON b.wRollTranNo = r.wTranNo
		WHERE isnull(b.wCompleteYear, '') + isnull(b.wCompleteMonth, '') != ''
			AND b.wCompleteYear + b.wCompleteMonth <> r.wRollYearMth
			-- IOU/股/公司U Rolling which have not 日結及月結 
			-- INCLUDE 離場 及 未離場 (STATUS:C, O), (NORMAL-日結, MONTHLY-月結)
			-- eIOUBonus - Status 'A'[未處理], Status 'P'[待處理], 'H'[待付款], 'C'[完成], 'I'[完成轉C]
			-- *** Need to Handle Status='P' because 待處理 will keep the Agent Commission base on BonusRate
			---
			;

		WITH cteAllRollTran AS
		(
			Select RowID, wCompNo, wAgentCodeIn, wTranNo, wCardCode, wCurrCode, wStatus from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wCompNo, wAgentCodeIn, wTranNo, wCardCode, wCurrCode, wStatus from dbo.eRollTran WITH (nolock)
		), cteAllRollTranDtl AS
		(
			Select RowID, wTranNo, wPeriodCodeIn, wCageCodeIn, wRollDateTime, wYear, wMonth  from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wTranNo, wPeriodCodeIn, wCageCodeIn, wRollDateTime, wYear, wMonth  from dbo.eRollTranDtl WITH (nolock)
		), cteAllIOUBonus AS (
		    SELECT wRollTranNo, wHoldAgentCodeIn, wStatus, wPartialPercentage, wDiffAmt FROM dbo.eIOUBonus AS eib
		    UNION ALL
		    SELECT wRollTranNo, wHoldAgentCodeIn, wStatus, wPartialPercentage, wDiffAmt FROM arch.vwIOUBonus AS vib
	     ), cteAllRollTranDtlRatio AS (
		     SELECT ertdr.wRollTypeCode, ertdr.wReferRID, ertdr.wRollRatio, ertdr.wRollInput FROM dbo.eRollTranDtlRatio AS ertdr
		     UNION ALL
		     SELECT vrtdr.wRollTypeCode, vrtdr.wReferRID, vrtdr.wRollRatio, vrtdr.wRollInput FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
	     ), TmpIOUBonus
		AS (
			SELECT b.wRollTranNo
				,b.wHoldAgentCodeIn
				,b.wStatus
				,b.wPartialPercentage
				,b.wDiffAmt
			FROM cteAllIOUBonus b
			LEFT JOIN cteAllRollTran rt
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
		FROM cteAllRollTranDtl rd
		INNER JOIN cteAllRollTran rt
			ON rt.wTranNo = rd.wTranNo
		INNER JOIN cteAllRollTranDtlRatio rr
			ON rr.wReferRID = rd.RowID
		LEFT JOIN TmpIOUBonus ib
			ON ib.wRollTranNo = rt.wTranNo
		LEFT JOIN dbo.mAgent m
			ON m.wAgentCodeIn = rt.wAgentCodeIn
		LEFT JOIN dbo.mCompany c
			ON c.wCompNo = rt.wCompNo
		WHERE rd.wYear = @sYear
			AND + rd.wMonth = @sMonth --And rr.wRollTypeCode != 'C'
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
