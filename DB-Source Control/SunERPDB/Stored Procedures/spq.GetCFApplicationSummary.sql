SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCFApplicationSummary] 
(
	@pStartDT AS DATETIME,
	@pEndDT AS DATETIME
)
AS
BEGIN
SET NOCOUNT ON;

--DECLARE
--	@pStartDT AS DATETIME,
--	@pEndDT AS DATETIME

DECLARE
	@sStartDT AS DATETIME,
	@sEndDT AS DATETIME
    
	SET @sStartDT = ISNULL	(@pStartDT, '2000-01-01 00:00:00')
    SET @sEndDT =  ISNULL(@pEndDT, '2900-12-31 23:59:59')

	--IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
	--	DROP TABLE #sRtn

	 /*dbml
	DECLARE @sRtn TABLE (
		RecType VARCHAR(30), 
		MainType VARCHAR(30),
		MainTypeTitle NVARCHAR(50), 
		RecStatus NVARCHAR(50), 
		RecCount INT, 
		Amt NUMERIC(18,4)
	)

	SELECT * FROM @sRtn
	RETURN
	--*/


	CREATE TABLE #sRtn (
		RecType VARCHAR(30), 
		MainType VARCHAR(30),
		MainTypeTitle NVARCHAR(50), 
		RecStatus NVARCHAR(50), 
		RecCount INT, 
		Amt NUMERIC(18,4)
	)


	-- Get Current Date of Shift------------------------------------------------	
	DECLARE @sCutOffDate DATETIME
	DECLARE @sYear VARCHAR(4), @sMonth VARCHAR(2)
			,@sYearMth VARCHAR(6)

	--Select top 1 @sCutOffDate=wDate from eCompShift Where wCompNo = 10 Order by wDate desc, wShift desc

	SET @sCutOffDate = CONVERT(DATE, Getdate())

	SET @sYear = CONVERT(VARCHAR(4), YEAR(@sCutOffDate))
	SET @sMonth = right('0' + CAST(MONTH(@sCutOffDate) AS VARCHAR(2)),2)
	SET @sYearMth = @sYear + @sMonth;

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate


	CREATE TABLE #sCurrRate
	(
	wCurrCode VARCHAR(3),
	wFxRate NUMERIC(12, 6),
	wFxRateMonth NUMERIC(12, 6),
	wFxRateDefault NUMERIC(12, 6)
	);

	INSERT INTO #sCurrRate
	SELECT mc.wCurrCode,
	(
	SELECT TOP 1
	mcp.wFxRate
	FROM RollsMary.dbo.mCurrencyPeriod AS mcp
	WHERE mc.wCurrCode = mcp.wCurrCode
	AND mcp.wDate <= @sCutOffDate
	AND mcp.wToCurrCode = 'HKD'
	AND mcp.wType = 'DATE'
	ORDER BY mcp.wDate DESC
	),
	(
	SELECT TOP 1
	mcp.wFxRate
	FROM RollsMary.dbo.mCurrencyPeriod AS mcp
	WHERE mc.wCurrCode = mcp.wCurrCode
	AND mcp.wYearMth <= @sYearMth
	AND mcp.wToCurrCode = 'HKD'
	AND mcp.wType = 'MONTH'
	ORDER BY mcp.wYearMth DESC
	),
	ISNULL(
	(
	SELECT TOP 1
	mcp.wFxRate
	FROM RollsMary.dbo.mCurrencyPeriod AS mcp
	WHERE mc.wCurrCode = mcp.wCurrCode
	AND mcp.wType = 'DEFAULT'
	ORDER BY mcp.wYearMth DESC
	),
	1
	)
	FROM RollsMary.dbo.mCurrency AS mc;

	--SELECT * FROM #sCurrRate

	----


--
	BEGIN
		/*------------------------------------------------------------------------
			#1 AgLabel_App
		---------------------------------------------------------------------------*/
		;WITH cteAg AS (
			SELECT a.RecType, b.MainType, CASE b.MainType WHEN 'TO_CF_NON_STANDARD' THEN N'不活躍 > 不達標'
			WHEN 'REMOVE_LABEL' THEN N'不達標 > 達標'
			END AS MainTypeTitle,
			CASE WHEN	a.RecStatus = 'R' THEN 'Reject' ELSE 'Approve' END AS RecStatus
			--CASE WHEN a.RecStatus = 'R' THEN N'拒絕' ELSE N'批核' END AS RecStatus
			FROM AgentApplication a INNER JOIN AgentLabelApplicationDtl b ON a.AppRID = b.RowID
			WHERE a.RecType = 'AGLABEL_APP' and a.RecStatus in ('R', 'A', 'M')	-- Reject , Approve , DeptComplete
			AND a.ExaminedDt >= @sStartDT AND a.ExaminedDt <=@sEndDT
		)
		INSERT INTO #sRtn
		(
			RecType,
			MainType,
			MainTypeTitle,
			RecStatus,
			RecCount,
			Amt
		)
		SELECT 'AGLABEL_APP'  AS RecType, 
			cteAg.MainType, 
			cteAg.MainTypeTitle, 
			cteAg.RecStatus, COUNT(*) AS RecCount, 0 AS Amt FROM cteAg
		GROUP BY MainTypeTitle, MainType, RecStatus
		ORDER BY MainTypeTitle, MainType, RecStatus


		/*------------------------------------------------------------------------
			#2 Rolling_App
		---------------------------------------------------------------------------*/
		/*合資申請項目

		ONETIME_ROLLING  一次性入場
		PERIOD_ROLLING  期間限定入場
		ONETIME_WITHDRAW  一次性提款
		ONETIME_TRANSFER  一次性轉帳
		ONETIME_RTN_OTHERS_IOU 一次性回其他戶口M
		*/

		;WITH cteRo AS (
		SELECT a.RecType, b.MainType, 
		--CASE b.MainType 
		--	WHEN 'ONETIME_ROLLING' THEN N'一次性入場'
		--	WHEN 'PERIOD_ROLLING' THEN N'期間限定入場'
		--	WHEN 'ONETIME_WITHDRAW' THEN	N'一次性提款'
		--	WHEN 'ONETIME_TRANSFER' THEN N'一次性轉帳'
		--	WHEN 'ONETIME_RTN_OTHERS_IOU' THEN N'一次性回其他戶口M'
		--END AS MainTypeTitle,
		CASE WHEN	a.RecStatus = 'R' THEN 'Reject' ELSE 'Approve' END AS RecStatus,
		c.AppliedAmt AS AppliedAmt,
		c.CurrCode AS CurrCode,
		c.AppliedAmt * ISNULL(cr.wFxRateMonth,0) /10000 AS AppliedAmtHKD
		FROM AgentApplication a INNER JOIN RollingApplicationDtl b ON a.AppRID = b.RowID
		INNER JOIN RollingApplication c ON b.RowID = c.RowID
		LEFT OUTER JOIN #sCurrRate AS cr ON cr.wCurrCode = c.CurrCode
		WHERE a.RecType = 'ROLLING_APP' and a.RecStatus in ('R', 'A', 'M')	-- Reject , Approve , DeptComplete
		AND a.ExaminedDt >= @sStartDT AND a.ExaminedDt <=@sEndDT
		)
		INSERT INTO #sRtn
		(
			RecType,
			MainType,
			MainTypeTitle,
			RecStatus,
			RecCount,
			Amt
		)
		SELECT 'ROLLING_APP',
               b.MainType,
               lui.Title AS MainTypeTitle,
               b.RecStatus,
               b.RecCount,
               b.AppliedAmtHKD
		FROM 
		(
			(SELECT 'ROLLING_APP' AS RecType, MainType, RecStatus, COUNT(*) AS RecCount,
				CONVERT(INT, ROUND(SUM(
				AppliedAmtHKD
				--CASE CurrCode
				--WHEN 'PHP' THEN AppliedAmt*0.1614/10000
				--WHEN 'CNY' THEN AppliedAmt*1.1892/10000
				--WHEN 'AUD' THEN AppliedAmt*5.9633/10000
				--WHEN 'USD' THEN AppliedAmt*7.7523/10000
				--ELSE AppliedAmt/10000 END
				),0)) AS AppliedAmtHKD
			FROM cteRo
			GROUP BY MainType, RecStatus
			) AS b
			INNER JOIN dbo.LookUpItem lui ON lui.RecCode = b.MainType AND lui.RecType ='ROLLING_APP_MAIN_TYPE'
		)
		ORDER BY  lui.SeqNo, b.MainType, b.RecStatus


		/*------------------------------------------------------------------------
			#3 AcctInfo_App
		---------------------------------------------------------------------------*/
		/*戶口資料*/

		;WITH cteAc AS (
		SELECT a.RecType, 
		CASE WHEN	a.RecStatus = 'R' THEN 'Reject' ELSE 'Approve' END AS RecStatus
		--CASE WHEN a.RecStatus = 'R' THEN N'拒絕' ELSE N'批核' END AS RecStatus
		FROM AgentApplication a
		WHERE a.RecType = 'ACCTINFO_APP' and a.RecStatus in ('R', 'A', 'M')	-- Reject , Approve , DeptComplete
		AND a.ExaminedDt >= @sStartDT AND a.ExaminedDt <=@sEndDT
		)
		INSERT INTO #sRtn
		(
			RecType,
			MainType,
			MainTypeTitle,
			RecStatus,
			RecCount,
			Amt
		)
		SELECT RecType, 
			RecType AS MainType, 
			N'戶口資料修改' AS MainTypeTitle, 
			RecStatus, 
			COUNT(*) AS RecCount, 
			0 AS Amt 
		FROM cteAc
		GROUP BY RecType, RecStatus
		ORDER BY RecType, RecStatus
	END;

	SELECT RecType,
          MainType,
          MainTypeTitle,
          RecStatus,
          RecCount,
          Amt FROM #sRtn

	DROP TABLE IF EXISTS #sRtn
	DROP TABLE IF EXISTS #sCurrRate

END;

GO
