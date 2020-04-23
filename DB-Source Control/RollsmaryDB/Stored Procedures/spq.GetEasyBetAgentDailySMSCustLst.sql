SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetEasyBetAgentDailySMSCustLst] (
	@pAgentCodeIn VARCHAR(14),
	@pDate DATE
	/*
		exec [spq].[GetEasyBetAgentDailySMSCustLst] '1000049328', '2017-08-11'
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

	--SELECT @sYearMth = msp.wYear + msp.wMonth
	--FROM dbo.mSettlePeriod msp
	--WHERE @pDate BETWEEN msp.wStartDate AND msp.wEndDate
	--	AND msp.wCompNo = 95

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
		SELECT wDate, wYearMth
		FROM dbo.eTelebetTranInfo_EasyBet AS ettieb WITH (nolock)
		UNION ALL
		SELECT wDate, wYearMth
		FROM arch.vwTelebetTranInfo_EasyBet AS vttieb WITH (nolock) WHERE @sUseArcheTelebetTranInfo_EasyBet = 'Y'
	)
	SELECT TOP 1 @sYearMth = ttib.wYearMth
	FROM cteAllTelebetTranInfo_EasyBet ttib
	where wDate = @pDate

	;WITH cteAllTelebetTranInfo_EasyBet AS (
		SELECT RowID, wWinLoss, wRolling, wSessionID, wDate, wType, wYearMth, wTableCheckOutAmt
		FROM dbo.eTelebetTranInfo_EasyBet AS ettieb WITH (nolock)
		UNION ALL
		SELECT RowID, wWinLoss, wRolling, wSessionID, wDate, wType, wYearMth, wTableCheckOutAmt
		FROM arch.vwTelebetTranInfo_EasyBet AS vttieb WITH (nolock) WHERE @sUseArcheTelebetTranInfo_EasyBet = 'Y'
		), 
	cteAllTelebetTran AS (
		SELECT RowID, wAgentCodeIn, wCustomerRid, wCurrCode, wSessionID FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCustomerRid, wCurrCode, wSessionID FROM arch.vwTelebetTran AS vtt WITH (nolock) WHERE @sUseArcheTelebetTran = 'Y'
	),
	-- cteAllTelebetTranDtl AS (
	-- 	SELECT RowID, wTelebetTranRid, wType, wCurDateTime
	-- 	FROM dbo.eTelebetTranDtl
	-- 	UNION ALL
	-- 	SELECT RowID, wTelebetTranRid, wType, wCurDateTime
	-- 	FROM arch.vwTelebetTranDtl WHERE @sUseArch = 'Y'
	-- ),
	cteBetInfo
	AS (
		SELECT ett.wAgentCodeIn,
			ett.wCustomerRid,
			ett.wCurrCode,
			SUM(ettieb.wWinLoss) AS wTotWinLoss_Date,
			SUM(ettieb.wRolling) AS wTotRolling_Date,
			SUM(ettieb.wTableCheckOutAmt) AS wTotTableCheckOutAmt
		FROM cteAllTelebetTranInfo_EasyBet ettieb
		INNER JOIN cteAllTelebetTran ett
			ON ett.wSessionID = ettieb.wSessionID
		--LEFT JOIN @stmpCurrRate curr
		--	ON ett.wCurrCode = curr.wCurrCode
		WHERE ettieb.wDate = @pDate
			AND ett.wAgentCodeIn = @pAgentCodeIn
			AND ettieb.wType = 'DAY_END_SETTLE'
		GROUP BY ett.wAgentCodeIn,
			ett.wCustomerRid,
			ett.wCurrCode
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
		   cbi.wTotTableCheckOutAmt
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
