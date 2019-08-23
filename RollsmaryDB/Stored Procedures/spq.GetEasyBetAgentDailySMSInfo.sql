SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetEasyBetAgentDailySMSInfo] (
	@pAgentCodeIn VARCHAR(14),
	@pDate DATE
	/*
		exec [spq].[GetEasyBetAgentDailySMSInfo] '1000049328', '2017-08-11'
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
	DECLARE @sTotFundInAmt VARCHAR(100)
	DECLARE @sTotFundOutAmt VARCHAR(100)
	DECLARE @sEasyBetTotAmt VARCHAR(100)

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDate)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheTelebetTranInfo_EasyBet VARCHAR(1),
			@sUseArcheTelebetTran VARCHAR(1);

	SET @sTable = 'eTelebetTranInfo_EasyBet';
	SET @sDateTime = @pDate ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheTelebetTranInfo_EasyBet OUTPUT;

	SET @sTable = 'eTelebetTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheTelebetTran OUTPUT;

	;WITH cteAllTelebetTranInfo_EasyBet AS (
		SELECT RowID, wSessionID, wType, wDate, wHasFundIn, wHasBet, wCapital, wTableCheckOutAmt, wWithdrawal_Capital, wWithdrawal_Win
		FROM dbo.eTelebetTranInfo_EasyBet AS ettieb WITH (nolock)
		UNION ALL
		SELECT RowID, wSessionID, wType, wDate, wHasFundIn, wHasBet, wCapital, wTableCheckOutAmt, wWithdrawal_Capital, wWithdrawal_Win
		FROM arch.vwTelebetTranInfo_EasyBet AS vttieb WITH (nolock) WHERE @sUseArcheTelebetTranInfo_EasyBet = 'Y'
	), cteAllTelebetTran AS (
		SELECT RowID, wAgentCodeIn, wCurrCode, wSessionID FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCurrCode, wSessionID FROM arch.vwTelebetTran AS vtt WITH (nolock) WHERE @sUseArcheTelebetTran = 'Y'
	), cteEasyBetInfo_Date
	AS (
		SELECT ett.wAgentCodeIn,
			ett.wCurrCode,
			(SUM(ettieb.wCapital/ 10000)) AS wTotFundInAmt,
			SUM((CASE WHEN (ettieb.wWithdrawal_Capital + ettieb.wWithdrawal_Win) > 0 THEN (ettieb.wWithdrawal_Capital + ettieb.wWithdrawal_Win) ELSE ettieb.wTableCheckOutAmt END) / 10000) AS wTotFundOutAmt,
			SUM(ettieb.wTableCheckOutAmt/ 10000) AS wTotTableCheckOutAmt
		FROM cteAllTelebetTranInfo_EasyBet ettieb
		INNER JOIN cteAllTelebetTran ett
			ON ett.wSessionID = ettieb.wSessionID
		WHERE ettieb.wDate = @pDate
			AND ett.wAgentCodeIn = @pAgentCodeIn
			AND ettieb.wType = 'DAY_END_SETTLE'
		GROUP BY ett.wAgentCodeIn,
			ett.wCurrCode
		)
	SELECT @sTotFundInAmt = (
			SELECT '|' + cebi.wCurrCode + ':' + dbo.FormatNumber(cebi.wTotFundInAmt, 4, 0)
			FROM cteEasyBetInfo_Date cebi
			FOR XML PATH('')
			),
			@sTotFundOutAmt = (
			SELECT '|' + cebi.wCurrCode + ':' + dbo.FormatNumber(cebi.wTotFundOutAmt, 4, 0)
			FROM cteEasyBetInfo_Date cebi
			FOR XML PATH('')
			),
			@sEasyBetTotAmt = (
			SELECT '|' + cebi.wCurrCode + ':' + dbo.FormatNumber(cebi.wTotTableCheckOutAmt, 4, 0) 
			FROM cteEasyBetInfo_Date cebi
			FOR XML PATH('')
			)
	
	;WITH cteAllTelebetTranInfo_EasyBet AS (
		SELECT RowID, wSessionID, wType, wDate, wHasFundIn, wHasBet, wCapital, wTableCheckOutAmt 
		FROM dbo.eTelebetTranInfo_EasyBet AS ettieb WITH (nolock)
		UNION ALL
		SELECT RowID, wSessionID, wType, wDate, wHasFundIn, wHasBet, wCapital, wTableCheckOutAmt 
		FROM arch.vwTelebetTranInfo_EasyBet AS vttieb WITH (nolock) WHERE @sUseArcheTelebetTranInfo_EasyBet = 'Y'
	), cteAllTelebetTran AS (
		SELECT RowID, wAgentCodeIn, wCustomerRid, wSessionID FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCustomerRid, wSessionID FROM arch.vwTelebetTran AS vtt WITH (nolock) WHERE @sUseArcheTelebetTran = 'Y'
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
		),
	cteSum AS (
		SELECT cbi.wAgentCodeIn,
			ISNULL(SUM(CASE WHEN wBetCnt > 0 THEN 1 ELSE 0 END), 0) AS wTotCustBetCnt,
			ISNULL(SUM(CASE WHEN cbi.wFundInCnt > 0 THEN 1 ELSE 0 END), 0) AS wTotCustFundInCnt,
			ISNULL(STUFF(@sTotFundInAmt,1,1,''), '') AS wTotFundInAmt,
			ISNULL(STUFF(@sTotFundOutAmt,1,1,''), '') AS wTotFundOutAmt,
			ISNULL(STUFF(@sEasyBetTotAmt,1,1,''), '') AS wEasyBetTotAmt
		FROM cteBetInfo cbi
		GROUP BY cbi.wAgentCodeIn
	)
	Select
	s.wAgentCodeIn,
	ma.wAgentCode_Display,
	ma.wNickName AS wAgentNickName,
	ma.wCName AS wAgentCName,
	mamd.wCName AS wMDBossCName,
	mamd.wNickName AS wMDBossNickName,
	s.wTotCustBetCnt,
	s.wTotCustFundInCnt,
	s.wTotFundInAmt,
	s.wTotFundOutAmt,
	s.wEasyBetTotAmt
	FROM cteSum s
	LEFT JOIN mAgent ma ON ma.wAgentCodeIn = s.wAgentCodeIn
	LEFT JOIN mAgentExt mae ON mae.wAgentCodeIn = s.wAgentCodeIn
	LEFT JOIN mAgent mamd ON mamd.wUpLvlAgentCodeIn = s.wAgentCodeIn
		AND mamd.wType = 'AUTH'
		AND mamd.wAuthIdentity = 'MDBoss'
		AND mae.wIsPatron = 'Y'
END
GO
