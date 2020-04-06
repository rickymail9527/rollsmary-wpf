SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetEasyBetAgentDailySMSCustLst] (
	@pAgentCodeIn VARCHAR(14),
	@pDate DATE
	/*
		exec [test].[GetEasyBetAgentDailySMSCustLst] '1000049328', '2017-08-11'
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

	SELECT @sYearMth = msp.wYear + msp.wMonth
	FROM dbo.mSettlePeriod msp
	WHERE @pDate BETWEEN msp.wStartDate AND msp.wEndDate
		AND msp.wCompNo = 95

	;WITH cteAllTelebetTranInfo_EasyBet AS (
		SELECT RowID, wWinLoss, wRolling, wSessionID, wDate, wType, wYearMth, wTableCheckOutAmt
		FROM dbo.eTelebetTranInfo_EasyBet AS ettieb WITH (nolock)
		UNION ALL
		SELECT RowID, wWinLoss, wRolling, wSessionID, wDate, wType, wYearMth, wTableCheckOutAmt
		FROM arch.vwTelebetTranInfo_EasyBet AS vttieb WITH (nolock)
		), 
	cteAllTelebetTran AS (
		SELECT RowID, wAgentCodeIn, wCustomerRid, wCurrCode, wSessionID FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCustomerRid, wCurrCode, wSessionID FROM arch.vwTelebetTran AS vtt WITH (nolock)
	),
	cteAllTelebetTranDtl AS (
		SELECT RowID, wTelebetTranRid, wType, wCurDateTime
		FROM dbo.eTelebetTranDtl
		UNION ALL
		SELECT RowID, wTelebetTranRid, wType, wCurDateTime
		FROM arch.vwTelebetTranDtl
	),
	cteLastBetDtl
	AS (
		SELECT 
			ROW_NUMBER() OVER (PARTITION BY ettd.wTelebetTranRID ORDER BY ettd.wCurDateTime DESC) AS wRowOrder,
			ett.RowID, 
			CASE WHEN ISNULL(ettd.wType, '') = 'PLAYEXIT' THEN 'C' ELSE 'O' END AS wStatus
		FROM cteAllTelebetTran ett
		LEFT JOIN cteAllTelebetTranDtl ettd
			ON ett.RowID = ettd.wTelebetTranRid
		WHERE ett.wAgentCodeIn = @pAgentCodeIn
			AND ettd.wCurDateTime <= @pDate
	),
	cteBetInfo
	AS (
		SELECT ett.wAgentCodeIn,
			ett.wCustomerRid,
			ett.wCurrCode,
			SUM(ettieb.wWinLoss) AS wTotWinLoss_Date,
			SUM(ettieb.wRolling) AS wTotRolling_Date,
			SUM(ettieb.wTableCheckOutAmt) AS wTotTableCheckOutAmt,
			clbd.wStatus
		FROM cteAllTelebetTranInfo_EasyBet ettieb
		INNER JOIN cteAllTelebetTran ett
			ON ett.wSessionID = ettieb.wSessionID
		LEFT JOIN cteLastBetDtl clbd
			ON ett.RowID = clbd.RowID
			AND wRowOrder = 1
		--LEFT JOIN @stmpCurrRate curr
		--	ON ett.wCurrCode = curr.wCurrCode
		WHERE ettieb.wDate = @pDate
			AND ett.wAgentCodeIn = @pAgentCodeIn
			AND ettieb.wType = 'DAY_END_SETTLE'
		GROUP BY ett.wAgentCodeIn,
			ett.wCustomerRid,
			ett.wCurrCode,
			clbd.wStatus
		),
	cteBetInfo_Mth
	AS (
		SELECT cbi.wAgentCodeIn,
			cbi.wCustomerRid,
			cbi.wCurrCode,
			SUM(ettieb.wWinLoss) AS wTotWinLoss_Mth,
			SUM(ettieb.wRolling) AS wTotRolling_Mth
		FROM cteAllTelebetTranInfo_EasyBet ettieb
		INNER JOIN cteAllTelebetTran ett
			ON ett.wSessionID = ettieb.wSessionID
		INNER JOIN cteBetInfo cbi
			ON cbi.wAgentCodeIn = ett.wAgentCodeIn
				AND cbi.wCustomerRid = ett.wCustomerRid
		--LEFT JOIN @stmpCurrRate curr
		--	ON ett.wCurrCode = curr.wCurrCode
		WHERE ettieb.wYearMth = @sYearMth
			AND ett.wAgentCodeIn = @pAgentCodeIn
			AND ettieb.wType = 'DAY_END_SETTLE'
		GROUP BY cbi.wAgentCodeIn,
			cbi.wCustomerRid,
			cbi.wCurrCode
		)
	SELECT cbi.wAgentCodeIn ,
           cbi.wCustomerRid ,
		   REPLACE(mc.wTelbCustomerID, ma.wAgentCode_Old, ma.wAgentCode_Display) AS wTelbCustomerID,
		   mc.wCustCName,
		   mc.wCustEName,
           cbi.wCurrCode ,
           cbi.wTotWinLoss_Date ,
           cbi.wTotRolling_Date,
		   cbim.wTotWinLoss_Mth,
		   cbim.wTotRolling_Mth,
		   cbi.wTotTableCheckOutAmt,
		   cbi.wStatus
	FROM cteBetInfo cbi
	LEFT JOIN cteBetInfo_Mth cbim
		ON cbim.wAgentCodeIn = cbi.wAgentCodeIn
			AND cbim.wCustomerRid = cbi.wCustomerRid
			AND cbim.wCurrCode = cbi.wCurrCode
	INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = cbi.wAgentCodeIn
	INNER JOIN dbo.mCustomer mc
		ON cbi.wCustomerRid = mc.RowID

END
GO
