SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	exec [test].[GetCustomerTelb] '', '', '', '', '', '','', 1, 20
*/
CREATE PROCEDURE [test].[GetCustomerTelb] (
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
BEGIN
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

	WITH cteCustomerInfo
	AS (
		SELECT mc.RowID,
			mc.wAgentCodeIn,
			ma.wAgentCode_Display,
			mc.wCustCName,
			mc.wTelbCustomerID,
			mc.wTelbSMS,
			mc.wTelbCreditType,
			mc.wTelbCurrCode,
			mc.wTelbBPlayRatio,
			mc.wStatus,
			mc.wUpdBy
		FROM dbo.mCustomer mc
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = mc.wAgentCodeIn
		WHERE mc.wIsTelbet = 'Y'
			AND (
				@pAgentCodeIn = ''
				OR mc.wAgentCodeIn = @pAgentCodeIn
				)
			AND (
				@pStatus = ''
				OR mc.wStatus = @pStatus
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
			AND mc.wAgentCodeIn NOT IN ('3300023479', '3300020578')
			-- 需要HIDDEN 呢兩個AGENT 所有數據 2017-04-06
			AND wTelbAcctVer = 1 --hardcode 1 for verison 1 telb customer
		),
	cteActiveTelbCust
	AS (
		SELECT mctl.wSessionID
		FROM dbo.mCustomerTelebetLog mctl
		WHERE mctl.wType = 'CUSTLOG'
			AND mctl.wRollTranID > 0
			AND mctl.wRollingStatus NOT IN ('2', '9')
			AND mctl.wSessionID > 0
		),
	cteLastTelebetDtl
	AS (
		SELECT ettd.wTelebetTranRid,
			MAX(ettd.wCurDateTime) AS wLastCurDateTime
		FROM dbo.eTelebetTran ett
		INNER JOIN dbo.eTelebetTranDtl ettd
			ON ettd.wTelebetTranRid = ett.RowID
		WHERE ett.wStatus = 'O'
			AND ettd.wType = 'FUND_IN'
		GROUP BY wTelebetTranRid
		),
	cteActiveTelbCustV2
	AS (
		SELECT ett.RowID AS wTelebetTranRid,
			ettd.RowID AS wTelebetTranDtlRid,
			ett.wAgentCodeIn,
			ett.wCustomerRid,
			ett.wSessionID,
			ett.wStatus,
			ett.wSysStage,
			ettd.wBPlayRefNo
		FROM dbo.eTelebetTran ett
		INNER JOIN dbo.eTelebetTranDtl ettd
			ON ettd.wTelebetTranRid = ett.RowID
		INNER JOIN cteLastTelebetDtl cltelbDtl
			ON cltelbDtl.wTelebetTranRid = ett.RowID
				AND ettd.wCurDateTime = wLastCurDateTime
		WHERE ett.wStatus = 'O'
			AND ettd.wType = 'FUND_IN'
		),
	cteTelbV2BPlay
	AS (
		SELECT catcv.wCustomerRid,
			wSessionID,
			MAX(wBPlayRefNo) AS wLastBPlayRefNo
		FROM cteActiveTelbCustV2 catcv
		WHERE catcv.wBPlayRefNo <> ''
		GROUP BY catcv.wCustomerRid,
			wSessionID
		),
	cteTelbV2BPlayInfo
	AS (
		SELECT cttd.wCustomerRid,
			wSessionID,
			ebptd.wCapitalType,
			ebpt.wCapLimit,
			ebpt.wRollSource
		FROM cteTelbV2BPlay cttd
		LEFT JOIN dbo.eBPlayTran ebpt
			ON ebpt.wRefNo = cttd.wLastBPlayRefNo
		LEFT JOIN dbo.eBPlayTranDtl ebptd
			ON ebpt.RowID = ebptd.wBPlayTranRID
				AND ebptd.wSeqNo = 1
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
		SELECT mcb.wCustomerRID,
			mcb.wCurrCode,
			SUM(mcb.wTelBChip) AS wTelBChip
		FROM dbo.mCustomerBal mcb
		GROUP BY mcb.wCustomerRID,
			mcb.wCurrCode
		),
	cteData
	AS (
		SELECT ccif.RowID,
			ccif.wAgentCodeIn,
			ccif.wAgentCode_Display,
			ccif.wCustCName,
			ccif.wTelbCustomerID,
			ccif.wTelbSMS,
			ccif.wTelbCreditType,
			ccif.wTelbCurrCode,
			ccif.wTelbBPlayRatio,
			ccif.wStatus,
			ccif.wUpdBy,
			mu.wCName,
			CASE WHEN (ccif.wTelbCreditType = 'CHIPB') THEN N'存卡' WHEN (ccif.wTelbCreditType = 'CREDIT'
						) THEN N'批額' ELSE N'' END AS wTelbCashTypeStr,
			ctbcw.wTelBChip,
			isnull(cp.wAmountPoint, 0) AS wAmountPoint,
			isnull(cp.wTotAmount, 0) - ISNULL(ctr.wRollingAmt, 0) AS wTelbCreditAvaliable,
			ISNULL(wTelebetTranRid, 0) AS wTelebetTranRid,
			ISNULL(wTelebetTranDtlRid, 0) AS wTelebetTranDtlRid,
			ISNULL(catc.wStatus, 'C') AS wTelbStatus,
			ISNULL(catc.wSessionID, 0) AS wSessionID,
			ISNULL(catc.wSysStage, '1') AS wSysStage,
			ctvbi.wCapitalType,
			ctvbi.wCapLimit,
			ctvbi.wRollSource
		FROM cteCustomerInfo ccif
		LEFT JOIN cteTelbCustWallet ctbcw
			ON ccif.RowID = ctbcw.wCustomerRID
				AND ccif.wTelbCurrCode = ctbcw.wCurrCode
		LEFT OUTER JOIN dbo.mUsr AS mu
			ON ccif.wUpdBy = mu.RowID
		LEFT JOIN ctePoint cp
			ON ccif.wAgentCodeIn = cp.wAgentCodeIn
				AND ccif.RowID = cp.wCustomerRid
		LEFT JOIN cteTelbRolling ctr
			ON ccif.wAgentCodeIn = ctr.wAgentCodeIn
				AND ccif.RowID = ctr.wCustomerRid
		LEFT JOIN cteActiveTelbCustV2 catc
			ON ccif.wAgentCodeIn = catc.wAgentCodeIn
				AND ccif.RowID = catc.wCustomerRid
		LEFT JOIN cteTelbV2BPlayInfo ctvbi
			ON ccif.RowID = ctvbi.wCustomerRid
		),
	cteCnt
	AS (
		SELECT count(cd.RowID) AS wRecordCount
		FROM cteData cd
		)
	SELECT *
	FROM cteData cd,
		cteCnt cc
	ORDER BY cd.wTelbCustomerID OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY;
		/*


	;WITH cteActiveTelbCust
	AS (
		SELECT mctl.wSessionID
		FROM dbo.mCustomerTelebetLog mctl
		WHERE mctl.wType = 'CUSTLOG'
			AND mctl.wRollTranID > 0
			AND mctl.wRollingStatus NOT IN ('2', '9')
		),
	cteLastTelebetDtl
	AS (
		SELECT ettd.wTelebetTranRid,
			MAX(ettd.wCurDateTime) AS wLastCurDateTime
		FROM dbo.eTelebetTran ett
		INNER JOIN dbo.eTelebetTranDtl ettd
			ON ettd.wTelebetTranRid = ett.RowID
		WHERE ett.wStatus = 'O'
			AND ettd.wType = 'FUND_IN'
		GROUP BY wTelebetTranRid
		),
	cteActiveTelbCustV2
	AS (
		SELECT ett.RowID AS wTelebetTranRid,
			ettd.RowID AS wTelebetTranDtlRid,
			ett.wAgentCodeIn,
			ett.wCustomerRid,
			ett.wSessionID,
			ett.wStatus,
			ett.wSysStage,
			ettd.wBPlayRefNo
		FROM dbo.eTelebetTran ett
		INNER JOIN dbo.eTelebetTranDtl ettd
			ON ettd.wTelebetTranRid = ett.RowID
		INNER JOIN cteLastTelebetDtl cltelbDtl
			ON cltelbDtl.wTelebetTranRid = ett.RowID
				AND ettd.wCurDateTime = wLastCurDateTime
		WHERE ett.wStatus = 'O'
			AND ettd.wType = 'FUND_IN'
		),
	cteTelbV2BPlay
	AS (
		SELECT catcv.wCustomerRid, wSessionID, MAX(wBPlayRefNo) AS wLastBPlayRefNo
		FROM cteActiveTelbCustV2 catcv
		WHERE catcv.wBPlayRefNo <> ''
		GROUP BY catcv.wCustomerRid, wSessionID
		),
	cteTelbV2BPlayInfo
	AS (
		SELECT cttd.wCustomerRid, 
			wSessionID,
			ebptd.wCapitalType, 
			ebpt.wCapLimit,
			ebpt.wRollSource 
		FROM cteTelbV2BPlay cttd
		LEFT JOIN dbo.eBPlayTran ebpt
			ON ebpt.wRefNo = cttd.wLastBPlayRefNo
		LEFT JOIN dbo.eBPlayTranDtl ebptd
			ON ebpt.RowID = ebptd.wBPlayTranRID
			AND ebptd.wSeqNo = 1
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
			SUM(CASE WHEN etcb.wType = 'LIVE_WIN_LOSS' THEN wAmount * cl.wFxRate ELSE 0 END) AS 
			wAmountLiveWinLoss,
			SUM(CASE WHEN etcb.wType = 'GAME_OPERATOR' THEN wAmount * cl.wFxRate ELSE 0 END) AS wAmountGameOp,
			CASE WHEN (
						SUM(CASE WHEN etcb.wType IN ('WIN_LOSS', 'LIVE_WIN_LOSS'
										) THEN wAmount * cl.wFxRate ELSE 0 END) < 0
						) THEN 0 ELSE SUM(CASE WHEN etcb.wType IN ('WIN_LOSS', 'LIVE_WIN_LOSS'
									) THEN wAmount * cl.wFxRate ELSE 0 END) END AS wCustWallet,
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
			mu.wCName,
			mc.wStatus,
			mc.wLikeRemark,
			mc.wUpdBy,
			mc.wUpdDt,
			ma.wLineGrp,
			ma.wViewGrp,
			ma.wAgentCode_Display,
			ma.wAgentCode_Old,
			mc.wTelbCurrCode,
			wTelbWrittenLang,
			mc.wIsTelbet,
			mc.wTelbCustomerID,
			mc.wTelbPw,
			mc.wTelbSMS,
			mc.wTelbCreditType,
			CASE WHEN (mc.wTelbCreditType = 'CHIPB') THEN N'存卡' WHEN (mc.wTelbCreditType = 'CREDIT'
						) THEN N'批額' ELSE N'' END AS wTelbCashTypeStr,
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
			mc.wTelbAcctVer,
			ISNULL(wTelebetTranRid, 0) AS wTelebetTranRid,
			ISNULL(wTelebetTranDtlRid, 0) AS wTelebetTranDtlRid,
			ISNULL(catc.wStatus, 'C') AS wTelbStatus,
			ISNULL(catc.wSessionID, 0) AS wSessionID,
			ISNULL(catc.wSysStage, '1') AS wSysStage,
			ctvbi.wCapitalType, 
			ctvbi.wCapLimit,
			ctvbi.wRollSource
		FROM dbo.mCustomer AS mc
		LEFT JOIN (
			SELECT mcb.wCustomerRID,
				mcb.wCurrCode,
				SUM(mcb.wTelBChip) AS wTelBChip
			FROM dbo.mCustomerBal mcb
			GROUP BY mcb.wCustomerRID,
				mcb.wCurrCode
			) a
			ON mc.RowID = a.wCustomerRID
				AND mc.wTelbCurrCode = a.wCurrCode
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
		LEFT JOIN cteActiveTelbCustV2 catc
			ON mc.wAgentCodeIn = catc.wAgentCodeIn
				AND mc.RowID = catc.wCustomerRid
		LEFT JOIN cteTelbV2BPlayInfo ctvbi
			ON mc.RowID = ctvbi.wCustomerRid
		
		WHERE mc.wIsTelbet = 'Y'
		),
	cteData
	AS (
		SELECT cvc.RowID ,
               cvc.wCompNo ,
               cvc.wCageCodeIn ,
               cvc.wAgentCode ,
               cvc.wAgentCodeIn ,
               cvc.wAgentCName ,
               cvc.wAgentEName ,
               cvc.wCustCName ,
               cvc.wCustEName ,
               cvc.wCName ,
               cvc.wStatus ,
               cvc.wLikeRemark ,
               cvc.wUpdBy ,
               cvc.wUpdDt ,
               cvc.wLineGrp ,
               cvc.wViewGrp ,
               cvc.wAgentCode_Display ,
               cvc.wAgentCode_Old ,
               cvc.wTelbCurrCode ,
               cvc.wTelbWrittenLang ,
               cvc.wIsTelbet ,
               cvc.wTelbCustomerID ,
               cvc.wTelbPw ,
               cvc.wTelbSMS ,
               cvc.wTelbCreditType ,
               cvc.wTelbCashTypeStr ,
               cvc.wTelbCredit ,
               cvc.wTelbExpireDate ,
               cvc.wIsSetCustomerID ,
               cvc.wIsSetPassword ,
               cvc.wTelBChip ,
               cvc.wAmountPoint ,
               cvc.wAmountWinLoss ,
               cvc.wAmountLiveWinLoss ,
               cvc.wAmountGameOp ,
               cvc.wTelbCreditAvaliable ,
               cvc.wTelbCustWallet ,
               cvc.wTelbCustomerNumID ,
               cvc.wTelbAcctVer ,
               cvc.wTelebetTranRid ,
               cvc.wTelebetTranDtlRid ,
               cvc.wTelbStatus ,
               cvc.wSessionID ,
               cvc.wSysStage ,
               cvc.wCapitalType ,
               cvc.wCapLimit ,
               cvc.wRollSource
		FROM ctevwCustomer cvc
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
			AND wAgentCodeIn NOT IN ('3300023479', '3300020578') 
			-- 需要HIDDEN 呢兩個AGENT 所有數據 2017-04-06
			AND wTelbAcctVer = 1 --hardcode 1 for verison 1 telb customer
		),
	cteCnt
	AS (
		SELECT count(cd.RowID) AS wRecordCount
		FROM cteData cd
		)
	SELECT cd.RowID ,
           cd.wCompNo ,
           cd.wCageCodeIn ,
           cd.wAgentCode ,
           cd.wAgentCodeIn ,
           cd.wAgentCName ,
           cd.wAgentEName ,
           cd.wCustCName ,
           cd.wCustEName ,
           cd.wCName ,
           cd.wStatus ,
           cd.wLikeRemark ,
           cd.wUpdBy ,
           cd.wUpdDt ,
           cd.wLineGrp ,
           cd.wViewGrp ,
           cd.wAgentCode_Display ,
           cd.wAgentCode_Old ,
           cd.wTelbCurrCode ,
           cd.wTelbWrittenLang ,
           cd.wIsTelbet ,
           cd.wTelbCustomerID ,
           cd.wTelbPw ,
           cd.wTelbSMS ,
           cd.wTelbCreditType ,
           cd.wTelbCashTypeStr ,
           cd.wTelbCredit ,
           cd.wTelbExpireDate ,
           cd.wIsSetCustomerID ,
           cd.wIsSetPassword ,
           cd.wTelBChip ,
           cd.wAmountPoint ,
           cd.wAmountWinLoss ,
           cd.wAmountLiveWinLoss ,
           cd.wAmountGameOp ,
           cd.wTelbCreditAvaliable ,
           cd.wTelbCustWallet ,
           cd.wTelbCustomerNumID ,
           cd.wTelbAcctVer ,
           cd.wTelebetTranRid ,
           cd.wTelebetTranDtlRid ,
           cd.wTelbStatus ,
           cd.wSessionID ,
           cd.wSysStage ,
           cd.wCapitalType ,
           cd.wCapLimit ,
           cd.wRollSource ,
           cc.wRecordCount
	FROM cteData cd,
		cteCnt cc
	ORDER BY wAgentCode,
		wCustCName OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY;

	RETURN 0
	*/
END
GO
