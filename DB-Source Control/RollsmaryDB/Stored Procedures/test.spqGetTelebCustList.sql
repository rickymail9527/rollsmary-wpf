SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[spqGetTelebCustList] (
	/*
	 exec spqGetTelebCustList '', '', NULL, NULL, NULL                          -ALL
	 exec spqGetTelebCustList 'AA9707-888', '結算兄', NULL, NULL, NULL		    -By Name / ID
	 exec spqGetTelebCustList '', '', 'T', NULL, NULL						    -By Status
	 exec spqGetTelebCustList '', '', '', '2015-02-01', '2015-02-06'			-By Last Update
	 exec spqGetTelebCustList '', '', NULL, NULL, NULL, 1, 50					-PageSize
	 exec spqGetTelebCustList '', '', NULL, NULL, NULL, 1, 50, '1000010180'		-AgentCodeIn
	 
	 exec test.spqGetTelebCustList '', '','','A', '0001-02-01', '9999-02-06', 1, 200
	*/
	@pAgentCodeIn VARCHAR(14),
	@pCustId VARCHAR(25),
	@pCustCName NVARCHAR(30),
	@pStatus CHAR(1),
	@pLastUpdateFm DATETIME2(7),
	@pLastUpdateTo DATETIME2(7),
	@pPageNumber INT = 1,
	@pPageSize INT = 20
	)
AS
BEGIN
	SET NOCOUNT ON;
	SET @pPageNumber = @pPageNumber - 1;

	DECLARE @sCnt INT = 0;
	DECLARE @sDateCurr DATE

	SELECT @sDateCurr = MAX(mcp.wDate)
	FROM dbo.mCurrencyPeriod mcp
	WHERE mcp.wToCurrCode = 'CNY'

	-----------------------------------------------------------------------------
	CREATE TABLE #sCustomer (
		[RowID] [bigint] NOT NULL,
		[wAgentCodeIn] [varchar](14) NOT NULL,
		[wTelbCustomerID] [varchar](30) NULL,
		[wTelbCustomerNumID] [varchar](30) NULL,
		[wTelbShadowLoginID] [varchar](30) NULL,
		[wCustCName] [nvarchar](30) NULL,
		[wCustEName] [nvarchar](40) NULL,
		[wNickName] [nvarchar](40) NULL,
		[wStatus] [char](1) NOT NULL,
		[wTelbSMS] [varchar](200) NULL,
		[wTelbBPlayRatio] [numeric](18, 4) NOT NULL DEFAULT((0)),
		[wUpdDt] [datetime2](7) NULL,
		[wCreateDateTime] [datetime2](7) NULL
		)

	INSERT INTO #sCustomer (
		RowID,
		wAgentCodeIn,
		wTelbCustomerID,
		wTelbCustomerNumID,
		wTelbShadowLoginID,
		wCustCName,
		wCustEName,
		wNickName,
		wStatus,
		wTelbSMS,
		wTelbBPlayRatio,
		wUpdDt,
		wCreateDateTime
		)
	SELECT mc.RowID,
		mc.wAgentCodeIn,
		mc.wTelbCustomerID,
		mc.wTelbCustomerNumID,
		mc.wTelbShadowLoginID,
		mc.wCustCName,
		mc.wCustEName,
		mc.wNickName,
		mc.wStatus,
		mc.wTelbSMS,
		mc.wTelbBPlayRatio,
		mc.wUpdDt,
		mc.wCreateDateTime
	FROM dbo.mCustomer mc
	WHERE (
			mc.wAgentCodeIn = @pAgentCodeIn
			OR @pAgentCodeIn = ''
			)
		AND (
			mc.wTelbCustomerID = @pCustId
			OR @pCustId = ''
			)
		AND (
			mc.wCustCName = @pCustCName
			OR @pCustCName = ''
			)
		AND (
			mc.wStatus = @pStatus
			OR @pStatus = ''
			)
		AND (mc.wUpdDt BETWEEN @pLastUpdateFm AND @pLastUpdateTo)
		AND mc.wIsTelbet = 'Y'
	
	SELECT @sCnt = COUNT(1) FROM #sCustomer
		
	;WITH cteIOUSession
	AS (
		SELECT CAST(Left(ei.wTelbSessionID, charindex('_', ei.wTelbSessionID) - 1) AS BIGINT) AS wSessionID,
			ei.wAgentCodeIn,
			ei.wCustomerRid,
			ei.wAmount,
			ei.wTotSetAmt,
			ei.wCurrCode
		FROM dbo.eIOUTran ei
		WHERE RIGHT(ei.wTranType, 1) = 'O'
			AND ei.wStatus = 'O'
			AND ei.wTelbSessionID IS NOT NULL
			AND ei.wTelbSessionID NOT LIKE 'T%'
		),
	cteActiveTelbCust
	AS (
		SELECT mctl.wSessionID
		FROM dbo.mCustomerTelebetLog mctl
		WHERE mctl.wType = 'CUSTLOG'
			AND mctl.wRollTranID > 0
			AND mctl.wRollingStatus NOT IN ('2', '9')
		),
	cteIOUTran
	AS (
		SELECT ci.wAgentCodeIn,
			ci.wCustomerRid,
			sum(wAmount * cl.wFxRate) AS wAmount,
			sum(wTotSetAmt * cl.wFxRate) AS wTotSetAmt
		FROM cteActiveTelbCust catc
		INNER JOIN cteIOUSession ci
			ON catc.wSessionID = ci.wSessionID
		LEFT JOIN dbo.mCurrencyPeriod cl
			ON ci.wCurrCode = cl.wCurrCode AND cl.wToCurrCode  = 'CNY' AND cl.wType = 'DATE'
		WHERE cl.wDate = @sDateCurr
		GROUP BY ci.wAgentCodeIn,
			ci.wCustomerRid
		),
	ctePoint
	AS (
		SELECT etcb.wAgentCodeIn,
			etcb.wCustomerRid,
			SUM(CASE WHEN etcb.wType = 'POINT' THEN wAmount * cl.wFxRate ELSE 0 END) AS wAmountPoint,
			SUM(CASE WHEN etcb.wType = 'WIN_LOSS' THEN wAmount * cl.wFxRate ELSE 0 END) AS wAmountWinLoss,
			SUM(CASE WHEN etcb.wType = 'GAME_OPERATOR' THEN wAmount * cl.wFxRate ELSE 0 END) AS wAmountGameOp,
			SUM(wAmount * cl.wFxRate) AS wTotAmount
		FROM eTelebetCustBal etcb
		LEFT JOIN dbo.mCurrencyPeriod cl
			ON etcb.wCurrCode = cl.wCurrCode AND cl.wToCurrCode  = 'CNY' AND cl.wType = 'DATE'
		WHERE cl.wDate = @sDateCurr
		GROUP BY etcb.wAgentCodeIn,
			etcb.wCustomerRid
		),
	cteCustomerTelebetLog
	AS (
		SELECT mctl.wCustomerID,
			Max(mctl.wSessionID) AS wSessionID,
			Max(mctl.wRollTranID) AS wRollTranID,
			Max(mctl.wCompNo) AS wCompNo
		FROM dbo.mCustomerTelebetLog mctl
		WHERE mctl.wType = 'CUSTLOG'
			AND mctl.wRollingStatus = '1'
		GROUP BY mctl.wCustomerID
		)
	SELECT mc.RowID,
		@sCnt AS wTotRec,
		ma.wAgentCode,
		ma.wAgentCodeIn,
		mc.wTelbCustomerID,
		mc.wTelbCustomerNumID,
		mc.wTelbShadowLoginID,
		mc.wCustCName,
		mc.wCustEName,
		mc.wNickName,
		mc.wStatus,
		isnull(cp.wAmountPoint, 0) AS wAmountPoint,
		isnull(cp.wAmountWinLoss, 0) AS wAmountWinLoss,
		isnull(cp.wAmountGameOp, 0) AS wAmountGameOp,
		isnull(cp.wTotAmount, 0) - isnull(ciou.wAmount, 0) - isnull(ciou.wTotSetAmt, 0) AS wTotAmount,
		mc.wTelbSMS,
		mc.wUpdDt,
		mc.wCreateDateTime,
		CASE WHEN cctl.wCompNo = 36 THEN 'A' WHEN cctl.wCompNo = 33 THEN 'B' WHEN cctl.wCompNo = 30 THEN 'C' ELSE '' END AS wZoneCd,
		mc.wTelbBPlayRatio
	FROM #sCustomer mc
	LEFT JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = mc.wAgentCodeIn
	LEFT JOIN cteCustomerTelebetLog cctl
		ON cctl.wCustomerID = mc.wTelbCustomerID
	LEFT JOIN ctePoint cp
		ON mc.wAgentCodeIn = cp.wAgentCodeIn
			AND mc.RowID = cp.wCustomerRid
	LEFT JOIN cteIOUTran ciou
		ON mc.wAgentCodeIn = ciou.wAgentCodeIn
			AND mc.RowID = ciou.wCustomerRid
	ORDER BY mc.wTelbCustomerID DESC OFFSET @pPageNumber * @pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY
END
GO
