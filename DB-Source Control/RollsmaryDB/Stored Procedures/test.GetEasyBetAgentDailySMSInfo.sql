SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetEasyBetAgentDailySMSInfo] (
	@pAgentCodeIn VARCHAR(14),
	@pDate DATE
	/*
		exec [test].[GetEasyBetAgentDailySMSInfo] '1000049328', '2017-08-11'
	*/
)
AS
BEGIN
	SET NOCOUNT ON;

	-------Get Currency Rate--------------------------------------------------
	--DECLARE @stmpCurrRate TABLE(
	--	wCurrCode VARCHAR(3),
	--	wCName NVARCHAR(30),
	--	wEName VARCHAR(30),
	--	wFxRate DECIMAL(18, 6),
	--	wFxRateDivide DECIMAL(18, 6),
	--	wFxRate_Mth DECIMAL(18, 6),
	--	wFxRateDivide_Mth DECIMAL(18, 6),
	--	wToCurrCode VARCHAR(3),
	--	wCurrCodeAvailable CHAR(1)
	--	)
	
	--INSERT INTO @stmpCurrRate
	--SELECT * FROM [dbo].[fnGetCurrList_All]('', 'CNY', '', '')
	--------------------------------------------------------------------------

	DECLARE @sYearMth VARCHAR(6)
	DECLARE @sTotFundInAmt_Date VARCHAR(100)
	DECLARE @sTotFundOutAmt_Date VARCHAR(100)
	DECLARE @sTotTableCheckOutAmt VARCHAR(100)
	DECLARE @sTotFundInOutAmt_Mth VARCHAR(100)

	SELECT @sYearMth = msp.wYear + msp.wMonth
	FROM dbo.mSettlePeriod msp
	WHERE @pDate BETWEEN msp.wStartDate AND msp.wEndDate
		AND msp.wCompNo = 95

	;WITH cteAllTelebetTranInfo_EasyBet AS (
		SELECT RowID, wSessionID, wType, wDate, wHasFundIn, wHasBet, wCapital, wTableCheckOutAmt, wWithdrawal_Capital, wWithdrawal_Win
		FROM dbo.eTelebetTranInfo_EasyBet AS ettieb WITH (nolock)
		UNION ALL
		SELECT RowID, wSessionID, wType, wDate, wHasFundIn, wHasBet, wCapital, wTableCheckOutAmt, wWithdrawal_Capital, wWithdrawal_Win
		FROM arch.vwTelebetTranInfo_EasyBet AS vttieb WITH (nolock)
	), cteAllTelebetTran AS (
		SELECT RowID, wAgentCodeIn, wCurrCode, wSessionID FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCurrCode, wSessionID FROM arch.vwTelebetTran AS vtt WITH (nolock)
	), cteEasyBetInfo_Date
	AS (
		SELECT ett.wAgentCodeIn,
			ett.wCurrCode,
			(SUM(ettieb.wCapital/ 10000)) AS wTotFundInAmt,
			SUM((CASE WHEN (ettieb.wWithdrawal_Capital + ettieb.wWithdrawal_Win) > 0 THEN (ettieb.wWithdrawal_Capital + ettieb.wWithdrawal_Win) ELSE ettieb.wTableCheckOutAmt END) / 10000) AS wTotFundOutAmt,
			SUM(ettieb.wTableCheckOutAmt) AS wTotTableCheckOutAmt
		FROM cteAllTelebetTranInfo_EasyBet ettieb
		INNER JOIN cteAllTelebetTran ett
			ON ett.wSessionID = ettieb.wSessionID
		WHERE ettieb.wDate = @pDate
			AND ett.wAgentCodeIn = @pAgentCodeIn
			AND ettieb.wType = 'DAY_END_SETTLE'
		GROUP BY ett.wAgentCodeIn,
			ett.wCurrCode
		)
	SELECT @sTotFundInAmt_Date = (
			SELECT cebi.wCurrCode + ': ' + dbo.FormatNumber(cebi.wTotFundInAmt, 4, 0) + CHAR(10)
			FROM cteEasyBetInfo_Date cebi
			FOR XML PATH('')
			),
			@sTotFundOutAmt_Date = (
			SELECT cebi.wCurrCode + ': ' + dbo.FormatNumber(cebi.wTotFundOutAmt, 4, 0) + CHAR(10)
			FROM cteEasyBetInfo_Date cebi
			FOR XML PATH('')
			),
			@sTotTableCheckOutAmt = (
			SELECT cebi.wCurrCode + ': ' + dbo.FormatNumber(cebi.wTotTableCheckOutAmt, 4, 0) + CHAR(10)
			FROM cteEasyBetInfo_Date cebi
			FOR XML PATH('')
			)
	
	;WITH cteAllTelebetTranInfo_EasyBet AS (
		SELECT RowID, wSessionID, wYearMth, wType, wHasFundIn, wHasBet, wCapital, wTableCheckOutAmt, wWithdrawal_Capital, wWithdrawal_Win
		FROM dbo.eTelebetTranInfo_EasyBet AS ettieb WITH (nolock)
		UNION ALL
		SELECT RowID, wSessionID, wYearMth, wType, wHasFundIn, wHasBet, wCapital, wTableCheckOutAmt, wWithdrawal_Capital, wWithdrawal_Win
		FROM arch.vwTelebetTranInfo_EasyBet AS vttieb WITH (nolock)
	), cteAllTelebetTran AS (
		SELECT RowID, wAgentCodeIn, wCurrCode, wSessionID FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCurrCode, wSessionID FROM arch.vwTelebetTran AS vtt WITH (nolock)
	), cteEasyBetInfo_Mth
	AS (
		SELECT ett.wAgentCodeIn,
			ett.wCurrCode,
			(SUM(ettieb.wCapital - CASE WHEN (ettieb.wWithdrawal_Capital + ettieb.wWithdrawal_Win) > 0 THEN (ettieb.wWithdrawal_Capital + ettieb.wWithdrawal_Win) ELSE ettieb.wTableCheckOutAmt END) / 10000) AS wTotAmt
		FROM cteAllTelebetTranInfo_EasyBet ettieb
		INNER JOIN cteAllTelebetTran ett
			ON ett.wSessionID = ettieb.wSessionID
		WHERE ettieb.wYearMth = @sYearMth
			AND ett.wAgentCodeIn = @pAgentCodeIn
			AND ettieb.wType = 'DAY_END_SETTLE'
		GROUP BY ett.wAgentCodeIn,
			ett.wCurrCode
		)
	SELECT @sTotFundInOutAmt_Mth = (
			SELECT cebi.wCurrCode + ': ' + dbo.FormatNumber(cebi.wTotAmt, 4, 0) + CHAR(10)
			FROM cteEasyBetInfo_Mth cebi
			FOR XML PATH('')
			)
	
	;WITH cteAllTelebetTranInfo_EasyBet AS (
		SELECT RowID, wSessionID, wType, wDate, wHasFundIn, wHasBet, wCapital, wTableCheckOutAmt 
		FROM dbo.eTelebetTranInfo_EasyBet AS ettieb WITH (nolock)
		UNION ALL
		SELECT RowID, wSessionID, wType, wDate, wHasFundIn, wHasBet, wCapital, wTableCheckOutAmt 
		FROM arch.vwTelebetTranInfo_EasyBet AS vttieb WITH (nolock)
	), cteAllTelebetTran AS (
		SELECT RowID, wAgentCodeIn, wCustomerRid, wSessionID FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCustomerRid, wSessionID FROM arch.vwTelebetTran AS vtt WITH (nolock)
	), cteBetInfo
	AS (
		SELECT ett.wAgentCodeIn,
			ett.wCustomerRid,
			--SUM(ettieb.wCapital - ettieb.wTableCheckOutAmt) AS wFundInOutAmt,
			SUM(CASE WHEN ettieb.wHasBet = 'Y' THEN 1 ELSE 0 END) AS wBetCnt,
			SUM(CASE WHEN ettieb.wHasFundIn = 'Y' THEN 1 ELSE 0 END) AS wFundInCnt
		FROM cteAllTelebetTranInfo_EasyBet ettieb
		INNER JOIN cteAllTelebetTran ett
			ON ett.wSessionID = ettieb.wSessionID
		--LEFT JOIN @stmpCurrRate curr
		--	ON ett.wCurrCode = curr.wCurrCode
		WHERE ettieb.wDate = @pDate
			AND ett.wAgentCodeIn = @pAgentCodeIn
			AND ettieb.wType = 'DAY_END_SETTLE'
		GROUP BY ett.wAgentCodeIn,
			ett.wCustomerRid
		)
	SELECT cbi.wAgentCodeIn,
		ISNULL(SUM(CASE WHEN wBetCnt > 0 THEN 1 ELSE 0 END), 0) AS wTotCustBetCnt,
		ISNULL(SUM(CASE WHEN cbi.wFundInCnt > 0 THEN 1 ELSE 0 END), 0) AS wTotCustFundInCnt,
		ISNULL(@sTotFundInAmt_Date, '') AS wTotFundInAmt_Date_Str,
		ISNULL(@sTotFundOutAmt_Date, '') AS wTotFundOutAmt_Date_Str,
		ISNULL(@sTotTableCheckOutAmt, '') AS wTotTableCheckOutAmt_Str,
		ISNULL(@sTotFundInOutAmt_Mth, '') AS wTotFundInOutAmt_Mth_Str
	FROM cteBetInfo cbi
	GROUP BY cbi.wAgentCodeIn

END
GO
