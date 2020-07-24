SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAssetProjectTranSummary]
/*
	Description:
	************
	集團資產項目管理 Tab 

	Remarks: 
	********
	

	*/
    @pRefIOUInJson					NVARCHAR(MAX),
	@pAgentCodeInInJson				NVARCHAR(MAX),
	@pTempResultInJson				NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		TtlLoanAmt				NUMERIC(22,4), -- 總資產借貸(萬)  -> 總借貸
		TtlLoanRtnAmt			NUMERIC(22,4), -- 總資產借貸(萬)  -> 已回收
		TtlLoanRmnAmt			NUMERIC(22,4), -- 總資產借貸(萬)  -> 未回收
		
		TtlCurYearInterestAmt	NUMERIC(22,4), -- 本年收益(萬) -> 利息
		TtlCurYearIncomeAmt		NUMERIC(22,4), -- 本年收益(萬) -> 項目收益

		TtlCurMthRcvAmt			NUMERIC(22,4), -- 本月應收(萬) -> 總應收金額
		TtlCurMthRtnAmt			NUMERIC(22,4), -- 本月應收(萬) -> 已收金額
		TtlCurMthRmnAmt			NUMERIC(22,4), -- 本月應收(萬) -> 未收金額

		TtlCurYearCumInterestAmt	NUMERIC(22,4), -- 本年累計收益(萬)  -> 利息
		TtlCurYearCumIncomeAmt		NUMERIC(22,4) -- 本年累計收益(萬)  -> 項目收益
	)

	Select * from @sResult 
	RETURN;
	*/

	CREATE TABLE #sRefIOUMap (
		IOURefNo		VARCHAR(15)
	)

	CREATE TABLE #sAgentCodeInMap (
		AgentCodeIn		VARCHAR(14)
	)

	CREATE TABLE #sTempResultJson (
		TtlAssetIOULoanAmt			NUMERIC(22,4), -- 總資產借貸(萬) -> 總借貸 (假M 單) -- added on 03/07/2020
		TtlLoanRtnAmt				NUMERIC(22,4), -- 總資產借貸(萬)  -> 已回收
		
		TtlCurYearInterestAmt		NUMERIC(22,4), -- 本年收益(萬) -> 利息
		TtlCurYearIncomeAmt			NUMERIC(22,4), -- 本年收益(萬) -> 項目收益

		TtlCurMthRcvAmt				NUMERIC(22,4), -- 本月應收(萬) -> 總應收金額
		TtlCurMthRtnAmt				NUMERIC(22,4), -- 本月應收(萬) -> 已收金額
		TtlCurMthRmnAmt				NUMERIC(22,4), -- 本月應收(萬) -> 未收金額

		TtlCurYearCumInterestAmt	NUMERIC(22,4), -- 本年累計收益(萬)  -> 利息
		TtlCurYearCumIncomeAmt		NUMERIC(22,4) -- 本年累計收益(萬)  -> 項目收益
	)

	CREATE TABLE #sIOUList(
		AmountHKD			NUMERIC(22,4)
	)

	CREATE TABLE #sCurrRate_IOU (
		CurrCode	VARCHAR(3),
		ToCurrCode	VARCHAR(3),
		FxRate		NUMERIC(12,6),
		RateType	CHAR(1)
	)

	IF (ISNULL(@pRefIOUInJson,'') <> '')
	BEGIN
		INSERT INTO #sRefIOUMap
		(
		    IOURefNo
		)
		SELECT
			IOURefNo
		FROM OPENJSON (@pRefIOUInJson) 
		WITH 
		(
			IOURefNo		VARCHAR(15)		'$.IOURefNo'
		)
	END

	IF (ISNULL(@pAgentCodeInInJson,'') <> '')
	BEGIN
		INSERT INTO #sAgentCodeInMap
		(
		    AgentCodeIn
		)
		SELECT
			AgentCodeIn
		FROM  OPENJSON (@pAgentCodeInInJson) 
		WITH 
		(
			AgentCodeIn		VARCHAR(14)		'$.AgentCodeIn'
		)
	END
	
	IF (ISNULL(@pTempResultInJson,'') <> '')
	BEGIN
		INSERT INTO #sTempResultJson
		(
			TtlAssetIOULoanAmt, -- added on 03/07/2020
		    TtlLoanRtnAmt,
		    TtlCurYearInterestAmt,
		    TtlCurYearIncomeAmt,
		    TtlCurMthRcvAmt,
		    TtlCurMthRtnAmt,
		    TtlCurMthRmnAmt,
		    TtlCurYearCumInterestAmt,
		    TtlCurYearCumIncomeAmt
		)
		SELECT
			TtlAssetIOULoanAmt, -- added on 03/07/2020
			TtlLoanRtnAmt,
		    TtlCurYearInterestAmt,
		    TtlCurYearIncomeAmt,
		    TtlCurMthRcvAmt,
		    TtlCurMthRtnAmt,
		    TtlCurMthRmnAmt,
		    TtlCurYearCumInterestAmt,
		    TtlCurYearCumIncomeAmt
		FROM OPENJSON (@pTempResultInJson) 
		WITH 
		(
			TtlAssetIOULoanAmt			NUMERIC(22,4)		'$.TtlAssetIOULoanAmt', -- 總資產借貸(萬) -> 總借貸 (假M 單) -- added on 03/07/2020
			TtlLoanRtnAmt				NUMERIC(22,4)		'$.TtlLoanRtnAmt', -- 總資產借貸(萬)  -> 已回收
			TtlCurYearInterestAmt		NUMERIC(22,4)		'$.TtlCurYearInterestAmt', -- 本年收益(萬) -> 利息
			TtlCurYearIncomeAmt			NUMERIC(22,4)		'$.TtlCurYearIncomeAmt', -- 本年收益(萬) -> 項目收益

			TtlCurMthRcvAmt				NUMERIC(22,4)		'$.TtlCurMthRcvAmt', -- 本月應收(萬) -> 總應收金額
			TtlCurMthRtnAmt				NUMERIC(22,4)		'$.TtlCurMthRtnAmt', -- 本月應收(萬) -> 已收金額
			TtlCurMthRmnAmt				NUMERIC(22,4)		'$.TtlCurMthRmnAmt', -- 本月應收(萬) -> 未收金額

			TtlCurYearCumInterestAmt	NUMERIC(22,4)		'$.TtlCurYearCumInterestAmt', -- 本年累計收益(萬)  -> 利息
			TtlCurYearCumIncomeAmt		NUMERIC(22,4)		'$.TtlCurYearCumIncomeAmt'-- 本年累計收益(萬)  -> 項目收益
		)
	END

	INSERT INTO #sCurrRate_IOU
	(
	    CurrCode,
	    ToCurrCode,
	    FxRate,
	    RateType
	)	
	SELECT 
		wToCurr AS wCurrCode,
		wCurr AS wToCurrCode,
		1 / ISNULL(wFxRate,1) AS wFxRate,
		'D' AS wRateType
	FROM RollsMary.dbo.fnGetCurrListByDate('HKD', '', dbo.fnUTC8Now())


	INSERT INTO #sIOUList
	(
	    AmountHKD
	)
	SELECT
	ISNULL(eit.wAmount, 0) * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scri.FxRate ELSE eit.wFxRate END, 1) AS AmountHKD
	FROM RollsMary.dbo.eIOUTran eit
	INNER JOIN #sRefIOUMap srim 
		ON eit.wRefNo = srim.IOURefNo
	LEFT JOIN #sCurrRate_IOU AS scri
		ON scri.CurrCode = eit.wCurrCode
	WHERE
		eit.wIOUType = 'CH'
		AND RIGHT(eit.wTranType, 1) = 'O'

	INSERT INTO #sIOUList
	(
		AmountHKD
	)
	SELECT
	ISNULL(eit.wAmount, 0) * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scri.FxRate ELSE eit.wFxRate END, 1) AS AmountHKD
	FROM RollsMary.dbo.eIOUTran eit		
	INNER JOIN #sAgentCodeInMap AS sacim
		ON eit.wAgentCodeIn = sacim.AgentCodeIn
	LEFT JOIN #sCurrRate_IOU AS scri
		ON scri.CurrCode = eit.wCurrCode
	WHERE
		eit.wIOUType = 'CH'
		AND RIGHT(eit.wTranType, 1) = 'O'
	
	;WITH cteIOUSum AS (
		SELECT
		SUM(sil.AmountHKD) AS TtlLoanAmt
		FROM #sIOUList AS sil
	)
	SELECT
    ISNULL(cis.TtlLoanAmt, 0) + strj.TtlAssetIOULoanAmt AS TtlLoanAmt, -- updated on 03/07/2020
	strj.TtlLoanRtnAmt,
	CASE WHEN (ISNULL(cis.TtlLoanAmt, 0) + strj.TtlAssetIOULoanAmt) - strj.TtlLoanRtnAmt >= 0 THEN
		(ISNULL(cis.TtlLoanAmt, 0) + strj.TtlAssetIOULoanAmt )- strj.TtlLoanRtnAmt
		ELSE 0
	END AS TtlLoanRmnAmt,
	strj.TtlCurYearInterestAmt,
	strj.TtlCurYearIncomeAmt,
	strj.TtlCurMthRcvAmt,
	strj.TtlCurMthRtnAmt,
	strj.TtlCurMthRmnAmt,
	strj.TtlCurYearCumInterestAmt,
	strj.TtlCurYearCumIncomeAmt

	FROM #sTempResultJson strj, cteIOUSum cis

	
	
	IF OBJECT_ID('tempdb..#sRefIOUMap') IS NOT NULL
		DROP TABLE #sRefIOUMap

	IF OBJECT_ID('tempdb..#sAgentCodeInMap') IS NOT NULL
		DROP TABLE #sAgentCodeInMap
	
	IF OBJECT_ID('tempdb..#sTempResultJson') IS NOT NULL
		DROP TABLE #sTempResultJson

	IF OBJECT_ID('tempdb..#sIOUList') IS NOT NULL
		DROP TABLE #sIOUList

	IF OBJECT_ID('tempdb..#sCurrRate_IOU') IS NOT NULL
		DROP TABLE #sCurrRate_IOU

END
GO
