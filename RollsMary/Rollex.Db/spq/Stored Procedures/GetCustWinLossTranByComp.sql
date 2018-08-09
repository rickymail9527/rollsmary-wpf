CREATE PROCEDURE [spq].[GetCustWinLossTranByComp] (
	/*
		版面:場面-->場面管理, 報表-->場面管理 (輸嬴數)
		Remark: 報表-->場面管理(輸嬴數) 目前界面上還沒有，代碼已經存在
	*/
	@pLocation VARCHAR(50),
	@pLocationGrp VARCHAR(15),
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pLineGrp NVARCHAR(10),
	@pPlaceExcludeLineGrp VARCHAR(50),
	@pDate DATETIME,
	@pCurrCode VARCHAR(3),
	@pPageSize INT = 20,
	@pPageNum INT = 1
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sOpNewDbFlow  VARCHAR(1);
	SET @sOpNewDbFlow =  [dbo].[fnGetIsOpNewDbFlow]();

	;WITH cteAllRollTran AS
	(
		SELECT wAgentCodeIn, wTranNo, wAgentStaffName, wIsOperateTran, wTelbSessionID, wRefNoBPlay, wChipCode, wCardCode, wCurrCode FROM arch.vwRollTran WITH (NOLOCK)
		UNION
		SELECT wAgentCodeIn, wTranNo, wAgentStaffName, wIsOperateTran, wTelbSessionID, wRefNoBPlay, wChipCode, wCardCode, wCurrCode FROM dbo.eRollTran WITH (NOLOCK)
	),
	cteAgentBal
	AS (
		SELECT mab.wAgentCodeIn,
			mab.wCurrCode,
			SUM(mab.wStoreCashChip) AS wStoreCashChip,
			SUM(mab.wMthInterestAmt) AS wMthInterestAmt
		FROM dbo.mAgentBal AS mab
		INNER JOIN dbo.mCompany AS mc
			ON mab.wCompNo = mc.wCompNo
		GROUP BY mab.wAgentCodeIn,
			mab.wCurrCode
		),
	cteWinLossTran
	AS (
		SELECT ecwlt.*, (SELECT a2.wCName + ' '
					FROM mAgent a2 WHERE ((a2.wtype ='AGENT' AND a.wAgentCodeIn = a2.wAgentCodeIn )
					OR (a.wAgentCodeIn = a2.wUpLvlAgentCodeIn AND a2.wType = 'AUTH')) AND a2.wStatus='A'
					AND SUBSTRING(CONVERT(VARCHAR(10), a2.wBirthDate, 112),5,4) = SUBSTRING(CONVERT(VARCHAR(10), @pDate, 112),5,4)  --'0328'
					FOR XML PATH('')) AS wBCName
		FROM dbo.eCustWinLossTran ecwlt 
		LEFT JOIN cteAllRollTran AS rt WITH (NOLOCK)
		ON ecwlt.wRollTranNo = rt.wTranNo
		LEFT JOIN dbo.mAgent AS a WITH (NOLOCK)
		ON rt.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN dbo.mCompany AS c WITH (NOLOCK)
		ON c.wCompNo = ecwlt.wCompNo
		WHERE (ecwlt.wCurrCode = @pCurrCode
			OR @pCurrCode = '')
		AND
			(@pCompNo = 0
			 OR ecwlt.wCompNo = @pCompNo
				)
		AND 
			(@pCageCodeIn = ''
			OR ecwlt.wCageCodeIn = @pCageCodeIn)
		AND (
			(
				@pLineGrp = ''
				OR a.wLineGrp = @pLineGrp
				OR a.wViewGrp = @pLineGrp
				)
			OR (
				ecwlt.wRollTranNo IS NULL
				OR ecwlt.wRollTranNo = ''
				)
			)
		AND (CHARINDEX(a.wLineGrp, @pPlaceExcludeLineGrp) <= 0)
		AND (
			@pLocation = ''
			OR c.wLocation = @pLocation
			)
		AND (
			@pLocationGrp = ''
			OR c.wLocationGrp = @pLocationGrp
			)
		AND ecwlt.wDate = @pDate
		),
	cteTableFollower AS (
		SELECT 
			mt.wTableCodeIn, ecwlts.wFollowBy, mu.wCName AS wFollowByCName
		FROM dbo.eCustWinLossTableStaff ecwlts
		INNER JOIN dbo.mUsr mu
			ON mu.RowID = ecwlts.wFollowBy
		INNER JOIN dbo.mTable mt
			ON mt.RowID = ecwlts.wTableRID
		WHERE  ecwlts.wStatus = 'O'
	)
	SELECT cwt.RowID,
		c.wLocation AS wCompLocation,
		c.wLocationGrp AS wCompLocationGrp,
		cwt.wCompNo,
		cwt.wCageCodeIn,
		cwt.wRollTranNo,
		cwt.wDate,
		ISNULL(mc.wCustCName, N'') AS wCustName,
		cwt.wCapitalAmt,
		cwt.wCapitalRemark,
		cwt.wLeaveRemark,
		cwt.wCustRemark,
		cwt.wLikeRemark,
		cwt.wStartTime,
		cwt.wEndTime,
		cwt.wWinLoss,
		cwt.wWinLoss * ISNULL(cwt.wFxRate, 1) AS wWinLossHKD,
		cwt.wTableCodeIn,
		cwt.wRealStartTime,
		cwt.wCurrCode,
		cwt.wFxRate,
		cwt.wOperateType,
		cwt.wPlayType,
		cwt.wRealEndTime,
		cwt.wStatus,
		cwt.wRemark,
		cwt.wUpdBy,
		cwt.wUpdDt,
		a.wAgentCodeIn,
		a.wAgentCode,
		rt.wCardCode,
		a.wLineGrp,
		a.wViewGrp,
		a.wCName AS wAgentCName,
		a.wEName AS wAgentEName,
		a.wCreateDate,
		a.wAccountType,
		a.wSort1,
		a.wSort2,
		a.wSort3,
		ISNULL(ab.wMthInterestAmt, 0) AS wMthInterestAmt,
		ISNULL(ct.wCapitalAmt, 0) AS wShareAmt,
		ISNULL(ab.wStoreCashChip, 0) AS wStoreCashChip,
		cwt.wCustomerRid,
		rt.wAgentStaffName,
		u.wCName AS wUpdByCName,
		c.wCName AS wCompCName,
		cwt.wRollingAmt,
		cwt.wBatchNo,
		a.wAgentCode_Display,
		d.wTableCName AS wTableName,
		d.wRoomCName,
		mc.wEliteCodeIn,
		rt.wIsOperateTran,
		(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS BIGINT) ELSE otd.RowID END) AS wOperateTranDtlRID,
		(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS VARCHAR(5)) ELSE otd.wStatusOperate END) AS wOpStatusOperate,
		(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS VARCHAR(5)) ELSE otd.wStatusPlace END) AS wOpStatusPlace,
		(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS NUMERIC (18, 4)) ELSE otd.wAmount END) AS wOpAmount,
		(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS NUMERIC (18, 4)) ELSE otd.wRolling END) AS wOpRolling,
		(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS NUMERIC (18, 4)) ELSE otd.wWinLoss END) AS wOpWinLoss,
		cwt.wRouteUsrID,
		CASE WHEN ISNULL(rt.wTelbSessionID, -1) != -1 THEN CAST(rt.wTelbSessionID AS VARCHAR(35)) ELSE cwt.wRouteSessionID END 
		AS wRouteSessionID,
		rt.wRefNoBPlay,
		bpd.wSeqNo AS wBPlaySeqNo,
		bpa.wRatio AS wBPlayRatio,
		bp.wCapLimitAmt AS wBPlayCapLimitAmt,
		cwt.wAgentType,
		rt.wChipCode,
		CASE WHEN ecwld.wSeatID IS NOT NULL THEN cwt.wSeatType ELSE '' END AS wSeatType,
		ecwld.wSeatID,
		ISNULL(mae.wMarketLevelType, 'EMPTY') AS wMarketLevelType,
		--(SELECT game.wCName FROM dbo.mGame game WHERE game.RowID = d.wGameRid AND game.wStatus = 'A') AS wGameCName,
		--(SELECT game.wName FROM dbo.mGame game WHERE game.RowID = d.wGameRid AND game.wStatus = 'A') AS wGameName,
		ISNULL(mlu.wTitle,'')  AS wGameCName,
		ISNULL(mlu.wCode,'')  AS wGameName,
		d.wGameRid,
		cwt.wBCName,
		ISNULL(ecwls.wStatus, '') AS wFollowStatus,
		(CASE WHEN ISNULL(ecwls.wStatus, '') = '' THEN 'N' ELSE 'Y' END) AS wShowFollow,
		(SELECT TOP 1 flwmu.wCName
			FROM dbo.eCustWinLossStaff flw 
			INNER JOIN dbo.mUsr flwmu ON flw.wFollowBy = flwmu.RowID
			WHERE (flw.wStatus = 'O' OR flw.wStatus = 'C' OR flw.wStatus = 'S') AND flw.wCustWinLossTranRID = cwt.RowID
			ORDER BY flw.wStartDt DESC) AS wFollower,
		(SELECT TOP 1 flwmu.wCName
			FROM dbo.eCustWinLossStaff flw 
			INNER JOIN dbo.mUsr flwmu ON flw.wFollowBy = flwmu.RowID
			WHERE (flw.wStatus = 'P' OR flw.wStatus = 'E') AND flw.wCustWinLossTranRID = cwt.RowID) AS wPendingFollower,
		ctf.wFollowByCName AS wTableFollowByCName
	FROM cteWinLossTran AS cwt
	LEFT OUTER JOIN dbo.eCustWinLossDtl AS ecwld
		ON cwt.RowID = ecwld.wCustWinLossTranRID
	LEFT OUTER JOIN cteAllRollTran AS rt
		ON cwt.wRollTranNo = rt.wTranNo
	LEFT OUTER JOIN dbo.mAgent AS a
		ON rt.wAgentCodeIn = a.wAgentCodeIn
	LEFT OUTER JOIN dbo.mAgentExt AS mae
		ON a.wAgentCodeIn = mae.wAgentCodeIn
	LEFT OUTER JOIN (
		SELECT wAgentCodeIn,
			SUM(CASE WHEN wCurrCode = 'HKD' THEN wCapitalAmt ELSE 0 END) + SUM(CASE WHEN wCurrCode <> 'HKD' THEN 
							wForeignCapitalAmt * wFxRate ELSE 0 END) AS wCapitalAmt
		FROM eCreditTran WITH (NOLOCK)
		WHERE wStatus = 'O'
		GROUP BY wAgentCodeIn
		) AS ct
		ON rt.wAgentCodeIn = ct.wAgentCodeIn
	LEFT OUTER JOIN dbo.mUsr AS u WITH (NOLOCK)
		ON u.RowID = cwt.wUpdBy
	LEFT OUTER JOIN dbo.mCompany AS c WITH (NOLOCK)
		ON c.wCompNo = cwt.wCompNo
	LEFT OUTER JOIN dbo.mCustomer AS mc
		ON cwt.wCustomerRid = mc.RowID
	LEFT OUTER JOIN dbo.mTable AS d WITH (NOLOCK)
		ON d.wTableCodeIn = cwt.wTableCodeIn
	LEFT OUTER JOIN cteAgentBal AS ab
		ON rt.wAgentCodeIn = ab.wAgentCodeIn
			AND rt.wCurrCode = ab.wCurrCode
	LEFT OUTER JOIN dbo.eOperateTranDtl AS otd
		ON otd.wRollTranNo = rt.wTranNo
	LEFT OUTER JOIN dbo.eRollTranDtlBPlay AS rbp
		ON rbp.wTranNo = rt.wTranNo
	LEFT OUTER JOIN dbo.eBPlayTranDtl AS bpd
		ON bpd.RowID = rbp.wBPlayTranDtlRID
	LEFT OUTER JOIN dbo.eBPlayTran AS bp
		ON bp.wRefNo = rt.wRefNoBPlay
	LEFT OUTER JOIN dbo.eBPlayTranAgent AS bpa
		ON bpa.wBPlayTranRID = bp.RowID
			AND bpa.wAgentCodeIn = bp.wAgentCodeIn
	LEFT OUTER JOIN dbo.eCustWinLossStaff ecwls
		ON cwt.RowID = ecwls.wCustWinLossTranRID AND (ecwls.wStatus = 'S' OR ecwls.wStatus = 'O')
	LEFT OUTER JOIN dbo.mLookUp mlu
		ON mlu.wSeqNo = d.wGameRid  AND mlu.wType = 'GameType' AND mlu.wActive='Y' 
	LEFT JOIN cteTableFollower ctf
		ON ctf.wTableCodeIn = cwt.wTableCodeIn
	WHERE (
			@pCompNo = 0
			OR cwt.wCompNo = @pCompNo
			)
		AND 
			(
			@pCageCodeIn = ''
			OR cwt.wCageCodeIn = @pCageCodeIn)
		AND (
			(
				@pLineGrp = ''
				OR a.wLineGrp = @pLineGrp
				OR a.wViewGrp = @pLineGrp
				)
			OR (
				cwt.wRollTranNo IS NULL
				OR cwt.wRollTranNo = ''
				)
			)
		AND (CHARINDEX(a.wLineGrp, @pPlaceExcludeLineGrp) <= 0)
		AND (
			@pLocation = ''
			OR c.wLocation = @pLocation
			)
		AND (
			@pLocationGrp = ''
			OR c.wLocationGrp = @pLocationGrp
			)
		AND cwt.wDate = @pDate
		--AND mlu.wType = 'GameType' AND mlu.wActive='Y'
	ORDER BY cwt.wStatus DESC,
		a.wSort1,
		a.wSort2,
		a.wSort3 OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
END

GO


