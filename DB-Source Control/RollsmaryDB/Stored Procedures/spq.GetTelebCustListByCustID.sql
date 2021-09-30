SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTelebCustListByCustID] (
	/*
		exec spq.GetTelebCustListByCustID '', '','','A', '0001-02-01', '9999-02-06', 1, 200
		exec spq.GetTelebCustListByCustID '', 'AA0910-0156','','A', '0001-02-01', '9999-02-06', 1, 200
	*/
	@pAgentCodeIn VARCHAR(14),
	@pCustId VARCHAR(25),
	@pCustCName NVARCHAR(30),
	@pStatus CHAR(1),
	@pLastUpdateFm DATETIME2(7),
	@pLastUpdateTo DATETIME2(7),
	@pPlatform varchar(20),
	@pPageNumber INT = 1,
	@pPageSize INT = 20
	)
AS
BEGIN
	SET NOCOUNT ON;
	/* For DDMX
	DECLARE @rtn TABLE (
		RowId bigint,
		wTotRec int,
		wAgentCode varchar(40),
		wAgentCodeIn varchar(14),
		wAgentCode_Old varchar(40),
		wTelbCustomerID varchar(30),
		wTelbCustomerNumID varchar(30),
		wTelbShadowLoginID varchar(30),
		wTelbCurrCode varchar(3),
		wCustCName varchar(30),
		wCustEName varchar(40),
		wNickName varchar(40),
		wStatus char(1),
		wAmountPoint numeric(18, 4),
		wAmountWinLoss numeric(18, 4),
		wAmountLiveWinLoss numeric(18, 4),
		wAmountGameOp numeric(18, 4),
		wTotAmount numeric(18, 4),
		wTelbCustWallet NUMERIC(18,4),
		wTelbSMS varchar(200),
		wUpdDt Datetime2,
		wCreateDateTime Datetime2,
		wZoneCd char(1),
		wTelbBPlayRatio numeric(12, 6),
		wSessionID bigint,
		wRollTranID bigint,
		wTelbWrittenLang varchar(10) NULL,
		wTelbNotifyAgent varchar(10) NULL,
		wTelbCreditType	varchar(10) NULL,
		wIsTelbPremiumAcc Char(1),
		wUpLvlCustomerRid BIGINT,
		wUpLvlCustomerID varchar(30),
		wGameOpUserId varchar(30),
		wRemark nvarchar(200)
	)
	SELECT * FROM @rtn RETURN ;
		
	--*/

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
		[wTelbCurrCode] [varchar](3) NULL,
		[wCustCName] [nvarchar](30) NULL,
		[wCustEName] [nvarchar](40) NULL,
		[wNickName] [nvarchar](40) NULL,
		[wStatus] [char](1) NOT NULL,
		[wTelbSMS] [varchar](200) NULL,
		[wTelbBPlayRatio] [numeric](18, 4) NOT NULL DEFAULT((0)),
		[wUpdDt] [datetime2](7) NULL,
		[wCreateDateTime] [datetime2](7) NULL,
		[wTelbWrittenLang] [varchar](10) NULL,
		[wTelbNotifyAgent] [varchar](10) NULL,
		[wTelbCreditType] [varchar](10) NULL,
		[wIsTelbPremiumAcc] [CHAR](1) NOT NULL,
		[wUpLvlCustomerRid] [BIGINT] NOT NULL,
		[wGameOpUserId] [VARCHAR] (30) NULL,
		[wRemark] [NVARCHAR] (200) NULL
		)

	INSERT INTO #sCustomer (
		RowID,
		wAgentCodeIn,
		wTelbCustomerID,
		wTelbCustomerNumID,
		wTelbShadowLoginID,
		wTelbCurrCode,
		wCustCName,
		wCustEName,
		wNickName,
		wStatus,
		wTelbSMS,
		wTelbBPlayRatio,
		wUpdDt,
		wCreateDateTime,
		wTelbWrittenLang,
		wTelbNotifyAgent,
		wTelbCreditType,
		wIsTelbPremiumAcc,
		wUpLvlCustomerRid,
		wGameOpUserId,
		wRemark
		)
	SELECT mc.RowID,
		mc.wAgentCodeIn,
		mc.wTelbCustomerID,
		mc.wTelbCustomerNumID,
		mc.wTelbShadowLoginID,
		mc.wTelbCurrCode,
		mc.wCustCName,
		mc.wCustEName,
		mc.wNickName,
		mc.wStatus,
		mc.wTelbSMS,
		mc.wTelbBPlayRatio,
		mc.wUpdDt,
		mc.wCreateDateTime,
		mc.wTelbWrittenLang,
		mc.wTelbNotifyAgent,
		mc.wTelbCreditType,
		mc.wIsTelbPremiumAcc,
		mc.wUpLvlCustomerRid,
		mc.wGameOpUserId,
		mc.wRemark
	FROM dbo.mCustomer mc
	WHERE (
			mc.wAgentCodeIn = @pAgentCodeIn
			OR @pAgentCodeIn = ''
			)
		AND (
			mc.wTelbCustomerID = @pCustId
			OR mc.wTelbCustomerNumID = @pCustId
			)
		AND (
			mc.wCustCName = @pCustCName
			OR @pCustCName = ''
			)
		AND (
			mc.wStatus = @pStatus
			OR @pStatus = ' '
			)
		AND (mc.wUpdDt BETWEEN @pLastUpdateFm AND @pLastUpdateTo)
		AND mc.wIsTelbet = 'Y'
		AND (mc.wPlatform = @pPlatform OR @pPlatform = '')
	
	SELECT @sCnt = COUNT(1) FROM #sCustomer
		
	;WITH cteAllTelebetCustBal 
	AS (
		SELECT RowID, wAgentCodeIn, wCustomerRid, wType, wAmount, wCurrCode FROM dbo.eTelebetCustBal AS etcb WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wCustomerRid, wType, wAmount, wCurrCode FROM arch.vwTelebetCustBal AS vtcb WITH (nolock)
		), 
	cteActiveTelbCust
	AS (
		SELECT mctl.wSessionID
		FROM dbo.mCustomerTelebetLog mctl
		WHERE mctl.wType = 'CUSTLOG'
			AND mctl.wRollTranID > 0
			AND mctl.wRollingStatus NOT IN ('2', '9')
		),
	cteTelbRolling
	AS (
		SELECT mctl.wAgentCodeIn,
			mctl.wCustomerRid,
			SUM(mctl.wRolling) AS wRollingAmt
		FROM dbo.mCustomerTelebetLog mctl
		INNER JOIN cteActiveTelbCust catc
			ON mctl.wSessionID = catc.wSessionID
		WHERE mctl.wType IN ('BUYCHIP', 'BUYCHIPONCE')
			AND mctl.wRequestStatus = 'S'
		GROUP BY mctl.wAgentCodeIn,
			mctl.wCustomerRid
		),
	ctePoint AS (
		SELECT etcb.wAgentCodeIn,
			etcb.wCustomerRid,
			SUM(CASE WHEN etcb.wType = 'POINT' THEN wAmount * cl.wFxRate ELSE 0 END) AS wAmountPoint,
			SUM(CASE WHEN etcb.wType = 'WIN_LOSS' THEN wAmount * cl.wFxRate ELSE 0 END) AS wAmountWinLoss,
			SUM(CASE WHEN etcb.wType = 'LIVE_WIN_LOSS' THEN wAmount * cl.wFxRate ELSE 0 END) AS wAmountLiveWinLoss,
			SUM(CASE WHEN etcb.wType = 'GAME_OPERATOR' THEN wAmount * cl.wFxRate ELSE 0 END) AS wAmountGameOp,
			CASE WHEN (SUM(CASE WHEN etcb.wType IN ('WIN_LOSS', 'LIVE_WIN_LOSS') THEN wAmount * cl.wFxRate ELSE 0 END) < 0) 
				 THEN 0 
				 ELSE SUM(CASE WHEN etcb.wType IN ('WIN_LOSS', 'LIVE_WIN_LOSS') THEN wAmount * cl.wFxRate ELSE 0 END) 
			END AS wCustWallet,
			SUM(wAmount * cl.wFxRate) AS wTotAmount
		FROM cteAllTelebetCustBal etcb
		LEFT JOIN #sCustomer mc
			ON mc.RowID = etcb.wCustomerRid
		LEFT JOIN (
			SELECT *
			FROM dbo.fnGetCurrListByDate('', '', NULL)
			) cl
			ON etcb.wCurrCode = cl.wCurr
				AND mc.wTelbCurrCode = cl.wToCurr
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
			AND mctl.wRollingStatus in ('1', '3')
		GROUP BY mctl.wCustomerID
		)
	SELECT mc.RowID AS RowId,
		@sCnt AS wTotRec,
		ma.wAgentCode,
		ma.wAgentCodeIn,
		ma.wAgentCode_Old,
		mc.wTelbCustomerID,
		mc.wTelbCustomerNumID,
		mc.wTelbShadowLoginID,
		mc.wTelbCurrCode,
		mc.wCustCName,
		mc.wCustEName,
		mc.wNickName,
		isnull(mc.wStatus, ' ') AS wStatus,
		isnull(cp.wAmountPoint, 0) AS wAmountPoint,
		isnull(cp.wAmountWinLoss, 0) AS wAmountWinLoss,
		isnull(cp.wAmountLiveWinLoss, 0) AS wAmountLiveWinLoss,
		isnull(cp.wAmountGameOp, 0) AS wAmountGameOp,
		isnull(cp.wTotAmount, 0) - ISNULL(ctr.wRollingAmt, 0) AS wTotAmount,
		--ISNULL(cp.wTotAmount, 0) + ISNULL(ctcw.wCashChip, 0) - (CASE WHEN (isnull(cp.wAmountWinLoss, 0) > 0) THEN isnull(cp.wAmountWinLoss, 0) ELSE 0 END) - ISNULL(ctr.wRollingAmt, 0) AS wTotAmount,
		isnull(cp.wCustWallet, 0) AS wTelbCustWallet,
		mc.wTelbSMS,
		mc.wUpdDt,
		ISNULL(mc.wCreateDateTime, ma.wCreateDate) AS wCreateDateTime,
		CASE WHEN cctl.wCompNo = 36 THEN 'A' WHEN cctl.wCompNo = 33 THEN 'B' WHEN cctl.wCompNo = 30 THEN 'C' ELSE ' ' END AS wZoneCd,
		mc.wTelbBPlayRatio,
		cctl.wSessionID,
		cctl.wRollTranID,
		mc.wTelbWrittenLang,
		mc.wTelbNotifyAgent,
		mc.wTelbCreditType,
		mc.wIsTelbPremiumAcc,
		mc.wUpLvlCustomerRid,
		mc2.wTelbCustomerID AS wUpLvlCustomerID,
		mc.wGameOpUserId,
		mc.wRemark
	FROM #sCustomer mc
	LEFT JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = mc.wAgentCodeIn
	LEFT JOIN cteCustomerTelebetLog cctl
		ON cctl.wCustomerID = mc.wTelbCustomerID
	LEFT JOIN ctePoint cp
		ON mc.wAgentCodeIn = cp.wAgentCodeIn
			AND mc.RowID = cp.wCustomerRid
	LEFT JOIN cteTelbRolling ctr
		ON mc.wAgentCodeIn = ctr.wAgentCodeIn
			AND mc.RowID = ctr.wCustomerRid
	LEFT JOIN dbo.mCustomer mc2
		ON mc.wUpLvlCustomerRid = mc2.RowID
	ORDER BY ISNULL(mc.wCreateDateTime, ma.wCreateDate) DESC OFFSET (@pPageNumber - 1) * @pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY
END
GO
