SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--exec [spq].[GetCustWinLossTranByCompV2] '','',10,'1000000001','','','2014-10-05 00:00:00','','',N'戶口姓名'
CREATE PROCEDURE [spq].[GetCustWinLossTranByCompV2] (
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
	@pStatus varchar(1),
	@pCustomerName nvarchar(50)
	)
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE @sOpNewDbFlow  VARCHAR(1);
	SET @sOpNewDbFlow =  [dbo].[fnGetIsOpNewDbFlow]();

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDate)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheBPlayTran VARCHAR(1),
			@sUseArcheCustWinLossTran VARCHAR(1),
			@sUseArcheRollTran VARCHAR(1);

	SET @sTable = 'eBPlayTran';
	SET @sDateTime = @pDate ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheBPlayTran OUTPUT;

	SET @sTable = 'eCustWinLossTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheCustWinLossTran OUTPUT;

	SET @sTable = 'eRollTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheRollTran OUTPUT;											

	;WITH cteAllBplayTran AS
	(
	    SELECT RowID, wCapLimitAmt, wAgentCodeIn, wRefNo FROM dbo.eBPlayTran AS ebpt WITH (nolock)
	    UNION ALL
	    SELECT RowID, wCapLimitAmt, wAgentCodeIn, wRefNo FROM arch.vwBPlayTran AS vbpt WITH (nolock) WHERE @sUseArcheBPlayTran = 'Y'
	),
	cteAllBplayTranDtl AS
	(
	    SELECT RowID, wSeqNo FROM dbo.eBPlayTranDtl AS ebptd WITH (nolock)
	    UNION ALL
	    SELECT RowID, wSeqNo FROM arch.vwBPlayTranDtl AS vbptd WITH (nolock) WHERE @sUseArcheBPlayTran = 'Y'
	),
	cteAllBPlayTranAgent AS (
	   SELECT RowID, wRatio, wBPlayTranRID, wAgentCodeIn FROM dbo.eBPlayTranAgent AS ebpta WITH (nolock)
	   UNION ALL
	   SELECT RowID, wRatio, wBPlayTranRID, wAgentCodeIn FROM arch.vwBPlayTranAgent AS vbpta WITH (nolock) WHERE @sUseArcheBPlayTran = 'Y'
	),
	cteAllRollTran AS
	(
		SELECT wAgentCodeIn, wTranNo, wAgentStaffName, wIsOperateTran, wTelbSessionID, wRefNoBPlay, wChipCode, wCardCode, wCurrCode FROM arch.vwRollTran WITH (NOLOCK) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		SELECT wAgentCodeIn, wTranNo, wAgentStaffName, wIsOperateTran, wTelbSessionID, wRefNoBPlay, wChipCode, wCardCode, wCurrCode FROM dbo.eRollTran WITH (NOLOCK)
	),
	--cteAllCreditTran AS (
	--	SELECT RowID, wAgentCodeIn, wCurrCode, wCapitalAmt, wForeignCapitalAmt, wFxRate, wStatus FROM dbo.eCreditTran AS ect WITH (nolock)
	--	UNION ALL
	--	SELECT RowID, wAgentCodeIn, wCurrCode, wCapitalAmt, wForeignCapitalAmt, wFxRate, wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
	--),
	cteAllCustWinLossStaff AS (
		SELECT RowID, wStatus, wFollowBy, wCustWinLossTranRID, wStartDt FROM dbo.eCustWinLossStaff AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wStatus, wFollowBy, wCustWinLossTranRID, wStartDt FROM arch.vwCustWinLossStaff AS vct WITH (nolock)
	),
	cteAllCustWinLossTran AS (
		SELECT RowID, wRollTranNo, wCurrCode, wCompNo, wCageCodeIn, wDate, wCapitalAmt, wCapitalRemark, wLeaveRemark, wCustRemark,
		wLikeRemark, wStartTime, wEndTime, wWinLoss, wFxRate, wTableCodeIn, wRealEndTime, wRealStartTime, wOperateType, wPlayType,
		wStatus, wRemark, wUpdBy, wUpdDt, wCustomerRid, wRollingAmt, wBatchNo, wAgentType, wSeatType, wRouteSessionID, wRouteUsrID,
		(CASE WHEN ISNULL(ecwlt.wRelateCustWLTranRID,0)=0 THEN RowID ELSE ecwlt.wRelateCustWLTranRID END) AS wRelateCustWLTranRID, wSMSRemark, wMDAgentType,wOpenSMSStatus, wAdmissionID
		FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
		UNION ALL
		SELECT RowID, wRollTranNo, wCurrCode, wCompNo, wCageCodeIn, wDate, wCapitalAmt, wCapitalRemark, wLeaveRemark, wCustRemark,
		wLikeRemark, wStartTime, wEndTime, wWinLoss, wFxRate, wTableCodeIn, wRealEndTime, wRealStartTime, wOperateType, wPlayType,
		wStatus, wRemark, wUpdBy, wUpdDt, wCustomerRid, wRollingAmt, wBatchNo, wAgentType, wSeatType, wRouteSessionID, wRouteUsrID,
		(CASE WHEN ISNULL(vcwlt.wRelateCustWLTranRID,0)=0 THEN RowID ELSE vcwlt.wRelateCustWLTranRID END) AS wRelateCustWLTranRID,wSMSRemark, wMDAgentType,wOpenSMSStatus, wAdmissionID
		FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock) WHERE @sUseArcheCustWinLossTran = 'Y'
	),
	cteWinLossTran
	AS (
		SELECT ecwlt.*, (SELECT a2.wCName + ' '
					FROM mAgent a2 WHERE ((a2.wtype ='AGENT' AND a.wAgentCodeIn = a2.wAgentCodeIn )
					OR (a.wAgentCodeIn = a2.wUpLvlAgentCodeIn AND a2.wType = 'AUTH')) AND a2.wStatus='A'
					AND SUBSTRING(CONVERT(VARCHAR(10), a2.wBirthDate, 112),5,4) = SUBSTRING(CONVERT(VARCHAR(10), @pDate, 112),5,4)  --'0328'
					FOR XML PATH('')) AS wBCName
		FROM cteAllCustWinLossTran ecwlt 
		INNER JOIN dbo.mCustomer mc ON ecwlt.wCustomerRid = mc.RowID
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
		AND (
			(mc.wCustCName LIKE N'%' + @pCustomerName + N'%') OR ISNULL(@pCustomerName,'') = ''
		) 
		),
	cteTableFollower AS (
		SELECT DISTINCT
			mt.wTableCodeIn, ecwlts.wFollowBy, mu.wCName AS wFollowByCName
		FROM dbo.eCustWinLossTableStaff ecwlts
		INNER JOIN dbo.mUsr mu
			ON mu.RowID = ecwlts.wFollowBy
		INNER JOIN dbo.mTable mt
			ON mt.RowID = ecwlts.wTableRID
		WHERE  ecwlts.wStatus = 'O'
	),
	cteTripDtl AS 
	(
		SELECT etd.RowID,etd.wTripRid,etd.wTableName,etd.wTableRid,etd.wStatus
		FROM dbo.eTripDtl etd
		WHERE etd.wStatus = 'A' AND etd.wTableName = 'eCustWinLossTran'
		UNION ALL
		SELECT arch.RowID, arch.wTripRid,arch.wTableName,arch.wTableRid,arch.wStatus
		FROM arch.vwTripDtl arch
		WHERE arch.wStatus = 'A' AND arch.wTableName = 'eCustWinLossTran'
	)
	, cteTrip AS
	(
		SELECT et.RowID,et.wAgentCodeIn,et.wTripTitle,et.wLocationGrp,et.wStartDateTime,et.wEndDateTime,et.wType,et.wTripType,et.wRemark,et.wStatus 
		FROM  dbo.eTrip AS et WITH (nolock)
		WHERE et.wStatus = 'A'
	    UNION ALL
	    SELECT vt.RowID,vt.wAgentCodeIn,vt.wTripTitle,vt.wLocationGrp,vt.wStartDateTime,vt.wEndDateTime,vt.wType,vt.wTripType,vt.wRemark,vt.wStatus 
		FROM arch.vwTrip AS vt WITH (nolock) 
		WHERE vt.wStatus = 'A'
	/*

	 這段會導致重複,因為下面又Join了一次
	    SELECT et.RowID,et.wAgentCodeIn,et.wTripTitle,et.wLocationGrp,et.wStartDateTime,et.wEndDateTime,et.wType,et.wTripType,et.wRemark,et.wStatus 
		FROM cteTripDtl ctd
		INNER JOIN dbo.eTrip AS et WITH (nolock) ON ctd.wTripRid = et.RowID
		WHERE et.wStatus = 'A'
	    UNION ALL
	    SELECT vt.RowID,vt.wAgentCodeIn,vt.wTripTitle,vt.wLocationGrp,vt.wStartDateTime,vt.wEndDateTime,vt.wType,vt.wTripType,vt.wRemark,vt.wStatus 
		FROM cteTripDtl ctd
		INNER JOIN  arch.vwTrip AS vt WITH (nolock) ON ctd.wTripRid = vt.RowID
		WHERE vt.wStatus = 'A'
		*/
	),
	cteVIPCardLst AS
     (
 	   SELECT
 		  c.wAgentCodeIn,
 		  c.wCustomerRID,
 		  comp.wCompNo,
 		  c.wMemberClubID
 	   FROM dbo.mCustomerMemberClub AS c
 	   INNER JOIN dbo.mLookUp l ON l.wType = 'MEMBERSHIP_CLUB'
 						  AND c.wMemberClubRID = l.wSeqNo
 	   INNER JOIN dbo.mCompMemberClub comp ON comp.wCode = l.wCode
 	   --WHERE comp.wCompNo = 10
     ),
 	    cteGroupedVIPCard AS
     (
 	   SELECT
 		  vcl.wAgentCodeIn,
 		  vcl.wCustomerRID,
 		  vcl.wCompNo,
 		  wMemberClubID = STUFF((   SELECT ', ' + vcl2.wMemberClubID
 							   FROM cteVIPCardLst AS vcl2
 							   WHERE vcl2.wAgentCodeIn = vcl.wAgentCodeIn
 								    AND vcl2.wCustomerRID = vcl.wCustomerRID
 								    AND vcl2.wCompNo = vcl.wCompNo
 							   FOR XML PATH('')
 						    ), 1, 2, ''
 						   )
 	   FROM cteVIPCardLst AS vcl
 	   GROUP BY vcl.wAgentCodeIn,
 			  vcl.wCustomerRID,
 			  vcl.wCompNo
     ),
	 ctePitGamingInfo AS (
		SELECT pgi.AdmissionID AS wAdmissionID, COUNT(1) AS wCapitalCnt
		FROM SUNERP.dbo.PitGamingInfo pgi WITH(NOLOCK)
		WHERE pgi.RecType = 'CAPITAL'
		GROUP BY pgi.AdmissionID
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
		--cwt.wTableCodeIn,
		CAST(ISNULL(cwt.wTableCodeIn,0) AS BIGINT) AS wTableCodeIn,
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
		cwt.wSMSRemark,
		cwt.wMDAgentType,
		a.wAgentCodeIn,
		a.wAgentCode,
		rt.wCardCode,
		a.wLineGrp,
		a.wViewGrp,
		a.wCName AS wAgentCName,
		a.wEName AS wAgentEName,
		a.wNickName AS wAgentNickName,
		a.wCreateDate,
		a.wAccountType,
		a.wSort1,
		a.wSort2,
		a.wSort3,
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
		cwt.wSeatType,
		ecwld.wSeatID,
		--ISNULL(mae.wMarketLevelType, 'EMPTY') AS wMarketLevelType,
		--(SELECT game.wCName FROM dbo.mGame game WHERE game.RowID = d.wGameRid AND game.wStatus = 'A') AS wGameCName,
		--(SELECT game.wName FROM dbo.mGame game WHERE game.RowID = d.wGameRid AND game.wStatus = 'A') AS wGameName,
		ISNULL(mlu.wTitle,'')  AS wGameCName,
		ISNULL(mlu.wCode,'')  AS wGameName,
		d.wGameRid,
		cwt.wBCName,
		ISNULL(ecwls.wStatus, '') AS wFollowStatus,
		(CASE WHEN ISNULL(ecwls.wStatus, '') = '' THEN 'N' ELSE 'Y' END) AS wShowFollow,
		(SELECT TOP 1 flwmu.wCName
			FROM cteAllCustWinLossStaff flw 
			INNER JOIN dbo.mUsr flwmu ON flw.wFollowBy = flwmu.RowID
			WHERE (flw.wStatus = 'O' OR flw.wStatus = 'C' OR flw.wStatus = 'S') AND flw.wCustWinLossTranRID = cwt.RowID
			ORDER BY flw.wStartDt DESC) AS wFollower,
		(SELECT TOP 1 flwmu.wCName
			FROM cteAllCustWinLossStaff flw 
			INNER JOIN dbo.mUsr flwmu ON flw.wFollowBy = flwmu.RowID
			WHERE (flw.wStatus = 'P' OR flw.wStatus = 'E') AND flw.wCustWinLossTranRID = cwt.RowID) AS wPendingFollower,
		ctf.wFollowByCName AS wTableFollowByCName,
		(CASE WHEN ISNULL(ctd.wTripRid, 0) = 0 THEN 'N' ELSE 'Y' END) AS wIsTrip,
		 ISNULL(ctd.wTripRid, 0) AS wTripRid,
		 cast('' AS varchar(100)) as wMemberClubID,
		 ISNULL(draft.wStatus,cwt.wStatus) AS wIpadStatus,
		 CAST(ISNULL(draft.wTableAmt_IPad,0) AS INT) AS wTableAmt_IPad,
		 ISNULL(draft.wCapitalRemark_IPad, '') AS wCapitalRemark_IPad,
		 ISNULL(draft.wLeaveRemark_IPad, '') AS wLeaveRemark_IPad,
		 ISNULL(cwtrl.wRealStartTime,cwt.wRealStartTime) AS wFirstRealStartTime,
		 ISNULL(gvc.wMemberClubID, '') AS wVIPCard,
		 cwt.wOpenSMSStatus,
		 cwt.wAdmissionID,
		 IIF(ISNULL(pgi.wCapitalCnt,0) > 0, 'Y', 'N') AS wIsUsedRouteMachine --OP#25261，場面管理加使用路址機, 自動按IPAD 有沒有輸入本金,如有為[是]，否則為[否]
	FROM cteWinLossTran AS cwt
	LEFT OUTER JOIN dbo.eCustWinLossDtl AS ecwld
		ON cwt.RowID = ecwld.wCustWinLossTranRID
	LEFT OUTER JOIN cteAllRollTran AS rt
		ON cwt.wRollTranNo = rt.wTranNo
	LEFT OUTER JOIN dbo.mAgent AS a
		ON rt.wAgentCodeIn = a.wAgentCodeIn
	--LEFT OUTER JOIN dbo.mAgentExt AS mae
	--	ON a.wAgentCodeIn = mae.wAgentCodeIn
	--LEFT OUTER JOIN (
	--	SELECT wAgentCodeIn,
	--		SUM(CASE WHEN wCurrCode = 'HKD' THEN wCapitalAmt ELSE 0 END) + SUM(CASE WHEN wCurrCode <> 'HKD' THEN 
	--						wForeignCapitalAmt * wFxRate ELSE 0 END) AS wCapitalAmt
	--	FROM cteAllCreditTran
	--	WHERE wStatus = 'O'
	--	GROUP BY wAgentCodeIn
	--	) AS ct
	--	ON rt.wAgentCodeIn = ct.wAgentCodeIn
	LEFT OUTER JOIN dbo.mUsr AS u WITH (NOLOCK)
		ON u.RowID = cwt.wUpdBy
	LEFT OUTER JOIN dbo.mCompany AS c WITH (NOLOCK)
		ON c.wCompNo = cwt.wCompNo
	LEFT OUTER JOIN dbo.mCustomer AS mc
		ON cwt.wCustomerRid = mc.RowID
	LEFT OUTER JOIN dbo.mTable AS d WITH (NOLOCK)
		ON d.wTableCodeIn = cwt.wTableCodeIn
	LEFT OUTER JOIN dbo.eOperateTranDtl AS otd
		ON otd.wRollTranNo = rt.wTranNo
	LEFT OUTER JOIN dbo.eRollTranDtlBPlay AS rbp
		ON rbp.wTranNo = rt.wTranNo
	LEFT OUTER JOIN cteAllBPlayTranDtl AS bpd
		ON bpd.RowID = rbp.wBPlayTranDtlRID
	LEFT OUTER JOIN cteAllBPlayTran AS bp
		ON bp.wRefNo = rt.wRefNoBPlay
	LEFT OUTER JOIN cteAllBPlayTranAgent AS bpa
		ON bpa.wBPlayTranRID = bp.RowID
			AND bpa.wAgentCodeIn = bp.wAgentCodeIn
	LEFT OUTER JOIN cteAllCustWinLossStaff ecwls
		ON cwt.RowID = ecwls.wCustWinLossTranRID AND (ecwls.wStatus = 'S' OR ecwls.wStatus = 'O')
	LEFT OUTER JOIN dbo.mLookUp mlu
		ON mlu.wSeqNo = d.wGameRid  AND mlu.wType = 'GameType' AND mlu.wActive='Y' 
	LEFT JOIN cteTableFollower ctf
		ON ctf.wTableCodeIn = cwt.wTableCodeIn
	LEFT JOIN cteTripDtl ctd 
		ON cwt.wRelateCustWLTranRID = ctd.wTableRid AND ctd.wTableName = 'eCustWinLossTran'
	LEFT JOIN  cteTrip ct
		ON ct.RowID = ctd.wTripRid
	LEFT JOIN dbo.eCustWinLossDtl_Draft AS draft		--	Task #38388 場面app修改ver3_場面List (RollsMary) 加上IPAD狀態 20171011
		ON draft.wCustWinLossTranRID = cwt.RowID
     LEFT JOIN cteGroupedVIPCard AS gvc
	     ON gvc.wAgentCodeIn = rt.wAgentCodeIn AND gvc.wCustomerRID = cwt.wCustomerRid AND gvc.wCompNo = cwt.wCompNo
	 LEFT JOIN dbo.eCustWinLossTran cwtrl ON cwtrl.RowID = cwt.wRelateCustWLTranRID
	 LEFT JOIN ctePitGamingInfo pgi ON pgi.wAdmissionID = cwt.wAdmissionID 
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
		AND (
			@pStatus = '' OR @pStatus = cwt.wStatus
		)

		--AND mlu.wType = 'GameType' AND mlu.wActive='Y'
	ORDER BY cwt.wStatus DESC,
		a.wSort1,
		a.wSort2,
		a.wSort3

	--FETCH NEXT @pPageSize ROWS ONLY
END





GO
