
/*
	exec [spq].[GetCustomerTelb] '', '', '', '', '', '','', 1, 100
*/
CREATE PROCEDURE [spq].[GetCustomerTelb] (
	@pAgentCodeIn AS VARCHAR(14),
	@pStatus AS CHAR(1),
	@pCustCName AS NVARCHAR(30),
	@pTelbCustomerID AS VARCHAR(30),
	@pUserLineGrp AS VARCHAR(10),
	@pTelbSMS AS VARCHAR(30),
	@pSort AS VARCHAR(20),
	@pPageNum AS INT,
	@pPageSize AS INT
	)
AS
--string pAgentCodeIn, string pAgentCode, string pTel, string pCName
SET NOCOUNT ON;
SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
SET @pStatus = ISNULL(@pStatus, '');
SET @pCustCName = ISNULL(@pCustCName, '');
SET @pUserLineGrp = ISNULL(@pUserLineGrp, '');
SET @pTelbCustomerID = ISNULL(@pTelbCustomerID, '')
SET @pTelbSMS = ISNULL(@pTelbSMS, '')
SET @pSort = ISNULL(@pSort, 'DEFAULT');
SET @pPageSize = ISNULL(@pPageSize, 0);
SET @pPageNum = ISNULL(@pPageNum, 1);

IF @pPageSize <= 0
	SET @pPageSize = 0;

WITH cteActiveTelbCust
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
ctePoint
AS (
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
	FROM eTelebetCustBal etcb
	LEFT JOIN dbo.mCustomer mc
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
cteTelbCustWallet 
AS (
	SELECT mcb.wAgentCodeIn,
		mcb.wCustomerRID,
		SUM(mcb.wChip_Win * cl.wFxRate) AS wCashChip
	FROM dbo.mCustomerBal mcb
	INNER JOIN dbo.mCustomer mc
		ON mc.RowID = mcb.wCustomerRid
	LEFT JOIN (
		SELECT *
		FROM dbo.fnGetCurrListByDate('', '', NULL)
		) cl
		ON mcb.wCurrCode = cl.wCurr
			AND mc.wTelbCurrCode = cl.wToCurr
	WHERE mcb.wChip_Win > 0
	GROUP BY mcb.wAgentCodeIn,
		mcb.wCustomerRID
	),
ctevwCustomer
AS (
	SELECT mc.RowID,
		mc.wCompNo,
		mc.wCageCodeIn,
		ma.wAgentCode,
		mc.wAgentCodeIn,
		ma.wCName AS wAgentCName,
		ma.wEName AS wAgentEName,
		mc.wCustCName,
		mc.wCustEName,
		mc.wIDNo,
		mc.wNickName,
		mc.wFeatureRemark,
		mc.wAddress,
		mc.wOccupation,
		mc.wPost,
		mc.wSex,
		mc.wBirthDate,
		mc.wBirthNationality,
		mc.wIDType,
		mc.wIDNationality,
		CASE WHEN (mcp.wIDCopy IS NULL OR  mcp.wIDCopy = '') THEN 'N' ELSE 'Y' END AS wHavephoto,
		mu.wCName,
		mc.wStatus,
		mc.wLikeRemark,
		mc.wUpdBy,
		mc.wUpdDt,
		ma.wLineGrp,
		ma.wViewGrp,
		ma.wAgentCode_Display,
		ma.wAgentCode_Old,
		mcp.wIDCopy,
		mc.wGroup,
		mc.wImportRid,
		mc.wTelbCurrCode,
		wTelbWrittenLang,
		mc.wIsTelbet,
		mc.wTelbCustomerID,
		mc.wTelbPw,
		mc.wTelbSMS,
		mc.wTelbCreditType,
		CASE WHEN (mc.wTelbCreditType = 'CHIPB') THEN N'存卡' 
			 WHEN (mc.wTelbCreditType = 'CREDIT') THEN N'批額' 
			 ELSE N'' END AS wTelbCashTypeStr,
		mc.wTelbCredit,
		mc.wTelbExpireDate,
		'N' AS wIsSetCustomerID,
		'N' AS wIsSetPassword,
		a.wTelBChip,
		isnull(cp.wAmountPoint, 0) AS wAmountPoint,
		isnull(cp.wAmountWinLoss, 0) AS wAmountWinLoss,
		isnull(cp.wAmountLiveWinLoss, 0) AS wAmountLiveWinLoss,
		isnull(cp.wAmountGameOp, 0) AS wAmountGameOp,
		isnull(cp.wTotAmount, 0) - ISNULL(ctr.wRollingAmt, 0) AS wTelbCreditAvaliable,
		isnull(cp.wCustWallet, 0) AS wTelbCustWallet,
		mc.wTelbCustomerNumID,
		mc.wTelbAcctVer
	FROM dbo.mCustomer AS mc
	LEFT JOIN (
		SELECT mcb.wCustomerRID,
			mcb.wCurrCode,
			SUM(mcb.wTelBChip) AS wTelBChip
		FROM dbo.mCustomerBal mcb
		GROUP BY mcb.wCustomerRID, mcb.wCurrCode
		) a
		ON mc.RowID = a.wCustomerRID AND mc.wTelbCurrCode = a.wCurrCode
	LEFT OUTER JOIN dbo.mCustomerPhoto AS mcp
		ON mc.RowID = mcp.wRefRid
	LEFT OUTER JOIN dbo.mAgent AS ma
		ON mc.wAgentCodeIn = ma.wAgentCodeIn
	LEFT OUTER JOIN dbo.mUsr AS mu
		ON mc.wUpdBy = mu.RowID
	LEFT JOIN ctePoint cp
		ON mc.wAgentCodeIn = cp.wAgentCodeIn
			AND mc.RowID = cp.wCustomerRid
	LEFT JOIN cteTelbRolling ctr
		ON mc.wAgentCodeIn = ctr.wAgentCodeIn
			AND mc.RowID = ctr.wCustomerRid
	LEFT JOIN cteTelbCustWallet ctcw
		ON mc.wAgentCodeIn = ctcw.wAgentCodeIn
			AND mc.RowID = ctcw.wCustomerRid
	WHERE mc.wIsTelbet = 'Y'
	),
cteData
AS (
	SELECT RowID,
		wCompNo,
		wCageCodeIn,
		wAgentCode,
		wAgentCodeIn,
		wAgentCName,
		wAgentEName,
		wCustCName,
		wCustEName,
		wIDNo,
		wNickName,
		wFeatureRemark,
		wAddress,
		wOccupation,
		wPost,
		wSex,
		wBirthDate,
		wBirthNationality,
		wIDType,
		wIDNationality,
		wIDCopy,
		wHavephoto,
		wCName,
		wStatus,
		wLikeRemark,
		wUpdBy,
		wUpdDt,
		wLineGrp,
		wViewGrp,
		wAgentCode_Display,
		wAgentCode_Old,
		wGroup,
		wImportRid,
		wTelbCurrCode,
		wTelbWrittenLang,
		wIsTelbet,
		wTelbCustomerID,
		wTelbPw,
		wTelbSMS,
		wTelbCreditType,
		wTelbCashTypeStr,
		wTelbCredit,
		wTelbExpireDate,
		wIsSetCustomerID,
		wIsSetPassword,
		wTelBChip,
		wAmountPoint,
		wAmountWinLoss,
		wAmountLiveWinLoss,
		wAmountGameOp,
		wTelbCreditAvaliable,
		wTelbCustWallet,
		wTelbCustomerNumID
	FROM ctevwCustomer
	WHERE (
			@pAgentCodeIn = ''
			OR wAgentCodeIn = @pAgentCodeIn
			)
		AND (
			@pStatus = ''
			OR wStatus = @pStatus
			)
		AND (
			@pCustCName = ''
			OR wCustCName LIKE '%' + @pCustCName + '%'
			)
		AND (
			@pTelbCustomerID = ''
			OR wTelbCustomerID LIKE '%' + @pTelbCustomerID + '%'
			OR wTelbCustomerNumID LIKE '%' + @pTelbCustomerID + '%'
			)
		AND (wIsTelbet = 'Y')
		AND (
			@pUserLineGrp = ''
			OR wLineGrp = @pUserLineGrp
			OR wViewGrp = @pUserLineGrp
			)
		AND (
			@pTelbSMS = ''
			OR wTelbSMS LIKE '%' + @pTelbSMS + '%'
			)
		AND wAgentCodeIn NOT IN ('3300023479', '3300020578') -- 需要HIDDEN 呢兩個AGENT 所有數據 2017-04-06
		AND wTelbAcctVer = 1  --hardcode 1 for verison 1 telb customer
 	),
cteCnt
AS (
	SELECT count(cd.RowID) AS wRecordCount
	FROM cteData cd
	)
SELECT *
FROM cteData cd,
	cteCnt cc
ORDER BY wAgentCode,
	wCustCName OFFSET @pPageSize * (@pPageNum - 1) ROWS

FETCH NEXT @pPageSize ROWS ONLY;

RETURN 0