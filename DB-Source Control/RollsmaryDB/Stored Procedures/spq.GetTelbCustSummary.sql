SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTelbCustSummary] (
	/*
		exec [spq].[GetTelbCustSummary] '', N'人','A', '0001-02-01 00:00:00', '9999-02-06 00:00:00', 1, 20
	*/
	@pAgentCodeIn VARCHAR(14),
	@pCustId NVARCHAR(25),
	@pUpLvlCustomerRid BIGINT,
	@pStatus CHAR(1),
	@pLastUpdateFm DATETIME2(7),
	@pLastUpdateTo DATETIME2(7),
	@pPlatform VARCHAR(20),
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
		wSessionID_V2 BIGINT,
		wRollTranID bigint,
		wTelbWrittenLang varchar(10) NULL,
		wTelbNotifyAgent varchar(10) NULL,
		wTelbCreditType	varchar(10) NULL,
		wGameOpUserId varchar(30) NULL,
		wRemark nvarchar(200) NULL,
		wIsTelbPremiumAcc Char(1),
		wUpLvlCustomerRid BIGINT,
		wUpLvlCustomerID varchar(30)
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
		[RowID] [BIGINT] NOT NULL,
		[wAgentCodeIn] [VARCHAR](14) NOT NULL,
		[wTelbCustomerID] [VARCHAR](30) NULL,
		[wTelbCustomerNumID] [VARCHAR](30) NULL,
		[wTelbShadowLoginID] [VARCHAR](30) NULL,
		[wTelbCurrCode] [VARCHAR](3) NULL,
		[wCustCName] [NVARCHAR](30) NULL,
		[wCustEName] [NVARCHAR](40) NULL,
		[wNickName] [NVARCHAR](40) NULL,
		[wStatus] [CHAR](1) NOT NULL,
		[wTelbSMS] [VARCHAR](200) NULL,
		[wTelbBPlayRatio] [NUMERIC](18, 4) NOT NULL DEFAULT((0)),
		[wUpdDt] [DATETIME2](7) NULL,
		[wCreateDateTime] [DATETIME2](7) NULL,
		[wTelbWrittenLang] [VARCHAR](10) NULL,
		[wTelbNotifyAgent] [VARCHAR](10) NULL,
		[wTelbCreditType] [VARCHAR](10) NULL,
		[wGameOpUserId] [VARCHAR](30) NULL,
		[wRemark] [NVARCHAR](200) NULL,
		[wIsTelbPremiumAcc] [CHAR](1) NOT NULL,
		[wUpLvlCustomerRid] [BIGINT] NOT NULL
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
		wGameOpUserId,
		wRemark,
		wIsTelbPremiumAcc,
		wUpLvlCustomerRid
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
		mc.wGameOpUserId,
		mc.wRemark,
		wIsTelbPremiumAcc,
		wUpLvlCustomerRid
	FROM dbo.mCustomer mc
	WHERE   (
			mc.wAgentCodeIn = @pAgentCodeIn
			OR @pAgentCodeIn = ''
			)
		AND (
			mc.wTelbCustomerID LIKE '%' + @pCustId + '%'
			OR mc.wTelbCustomerNumID LIKE '%' + @pCustId + '%'
			OR mc.wCustCName LIKE N'%' + @pCustId + N'%'
			OR mc.wGameOpUserId LIKE '%' + @pCustId + '%'
			)
		AND (
			mc.wStatus = @pStatus
			OR @pStatus = ' '
			)
		AND (mc.wUpdDt BETWEEN @pLastUpdateFm AND @pLastUpdateTo)
		AND mc.wIsTelbet = 'Y'
		AND (mc.wUpLvlCustomerRid = @pUpLvlCustomerRid OR @pUpLvlCustomerRid = 0)
		--AND mc.wAgentCodeIn NOT IN ('3300023479', '3300020578') -- 需要HIDDEN 呢兩個AGENT 所有數據 2017-04-06
		--AND mc.wTelbAcctVer = 1
		AND (mc.wPlatform = @pPlatform OR @pPlatform = '')
	
	SELECT @sCnt = COUNT(1) FROM #sCustomer
		
	;WITH cteAllTelebetTran 
	AS (
		SELECT RowID, wSysStage, wSessionID, wCustomerRid, wStatus FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wSysStage, wSessionID, wCustomerRid, wStatus FROM arch.vwTelebetTran AS vtt WITH (nolock)
		), 
	cteAllTelebetCustBal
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
			Max(mctl.wCompNo) AS wCompNo,
			Max(mctl.wCageCodeIn) AS wCageCodeIn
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
		ISNULL(mtcs.wZoneCD, ' ') AS wZoneCd,
		mc.wTelbBPlayRatio,
		cctl.wSessionID,
		(CASE WHEN (ett.wSysStage IN ('208', '209')) THEN 0 ELSE ett.wSessionID END) AS wSessionID_V2,
		cctl.wRollTranID,
		mc.wTelbWrittenLang,
		mc.wTelbNotifyAgent,
		CASE WHEN (mc.wTelbNotifyAgent = 'EVERY_TIME') THEN '' ELSE mc.wTelbCreditType END AS wTelbCreditType,
		mc.wGameOpUserId,
		mc.wRemark,
		mc.wIsTelbPremiumAcc,
		mc.wUpLvlCustomerRid,
		mc2.wTelbCustomerID AS wUpLvlCustomerID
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
	LEFT JOIN cteAllTelebetTran ett
		ON ett.wCustomerRid = mc.RowID
			AND ett.wStatus = 'O'
	LEFT JOIN dbo.mTelebetCompSet mtcs
		ON cctl.wCompNo = mtcs.wCompNo
		AND mtcs.wCageCodeIn = cctl.wCageCodeIn
	ORDER BY ISNULL(mc.wCreateDateTime, ma.wCreateDate) DESC OFFSET (@pPageNumber - 1) * @pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY

	IF OBJECT_ID('tempdb..#sCustomer') IS NOT NULL
		DROP TABLE #sCustomer
END

GO
