SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


--exec [spq].[GetCustWinLossTranByCompV2] '','',10,'1000000001','','','2014-10-05 00:00:00','','',N'戶口姓名'
CREATE PROCEDURE [spq].[GetCustWinLossTranByCompV2_Offline] (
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
	@pStatus VARCHAR(1),
	@pCustomerName NVARCHAR(50)
	)
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE @sOpNewDbFlow  VARCHAR(1);
	SET @sOpNewDbFlow =  RollsMary.[dbo].[fnGetIsOpNewDbFlow]();

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = RollsMary.dbo.fnGetUseArch(@pDate)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheBPlayTran VARCHAR(1),
			@sUseArcheCustWinLossTran VARCHAR(1),
			@sUseArcheRollTran VARCHAR(1);

	SET @sTable = 'eBPlayTran';
	SET @sDateTime = @pDate ;
	EXEC RollsMary.spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheBPlayTran OUTPUT;

	SET @sTable = 'eCustWinLossTran';
	EXEC RollsMary.spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheCustWinLossTran OUTPUT;

	SET @sTable = 'eRollTran';
	EXEC RollsMary.spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheRollTran OUTPUT;											
	;WITH cteAllBplayTran AS
	(
	    SELECT RowID, wCapLimitAmt, wAgentCodeIn, wRefNo FROM RollsMary.dbo.eBPlayTran AS ebpt WITH (NOLOCK)
	    UNION ALL
	    SELECT RowID, wCapLimitAmt, wAgentCodeIn, wRefNo FROM RollsMary.arch.vwBPlayTran AS vbpt WITH (NOLOCK) WHERE @sUseArcheBPlayTran = 'Y'
	),
	cteAllBplayTranDtl AS
	(
	    SELECT RowID, wSeqNo FROM RollsMary.dbo.eBPlayTranDtl AS ebptd WITH (NOLOCK)
	    UNION ALL
	    SELECT RowID, wSeqNo FROM RollsMary.arch.vwBPlayTranDtl AS vbptd WITH (NOLOCK) WHERE @sUseArcheBPlayTran = 'Y'
	),
	cteAllBPlayTranAgent AS (
	   SELECT RowID, wRatio, wBPlayTranRID, wAgentCodeIn FROM RollsMary.dbo.eBPlayTranAgent AS ebpta WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wRatio, wBPlayTranRID, wAgentCodeIn FROM RollsMary.arch.vwBPlayTranAgent AS vbpta WITH (NOLOCK) WHERE @sUseArcheBPlayTran = 'Y'
	),
	cteAllWriteRollTran AS
	(
		SELECT wAgentCodeIn, wTranNo, wAgentStaffName, wIsOperateTran, wTelbSessionID, wRefNoBPlay, wChipCode, wCardCode, wCurrCode FROM RollsMary_Offline.arch.vwRollTran WITH (NOLOCK) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		SELECT wAgentCodeIn, wTranNo, wAgentStaffName, wIsOperateTran, wTelbSessionID, wRefNoBPlay, wChipCode, wCardCode, wCurrCode FROM RollsMary_Offline.dbo.eRollTran WITH (NOLOCK)
	),
	cteAllReadRollTran AS
	(
		SELECT ert.wAgentCodeIn, ert.wTranNo, ert.wAgentStaffName, ert.wIsOperateTran, ert.wTelbSessionID, ert.wRefNoBPlay, ert.wChipCode, ert.wCardCode, ert.wCurrCode 
		FROM RollsMary.arch.vwRollTran ert WITH (NOLOCK) 
		LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = ert.wTranNo
		WHERE wrt.wTranNo IS NULL
		AND @sUseArcheRollTran = 'Y'
		UNION ALL
		SELECT vrt.wAgentCodeIn, vrt.wTranNo, vrt.wAgentStaffName, vrt.wIsOperateTran, vrt.wTelbSessionID, vrt.wRefNoBPlay, vrt.wChipCode, vrt.wCardCode, vrt.wCurrCode 
		FROM RollsMary.dbo.eRollTran vrt WITH (NOLOCK)
		LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = vrt.wTranNo
		WHERE vrt.wTranNo IS NULL
	),
	cteAllRollTran AS
	(
		SELECT wAgentCodeIn, wTranNo, wAgentStaffName, wIsOperateTran, wTelbSessionID, wRefNoBPlay, wChipCode, wCardCode, wCurrCode FROM cteAllWriteRollTran
		UNION ALL
		SELECT wAgentCodeIn, wTranNo, wAgentStaffName, wIsOperateTran, wTelbSessionID, wRefNoBPlay, wChipCode, wCardCode, wCurrCode FROM cteAllReadRollTran
	),
	--cteAllCreditTran AS (
	--	SELECT RowID, wAgentCodeIn, wCurrCode, wCapitalAmt, wForeignCapitalAmt, wFxRate, wStatus FROM dbo.eCreditTran AS ect WITH (nolock)
	--	UNION ALL
	--	SELECT RowID, wAgentCodeIn, wCurrCode, wCapitalAmt, wForeignCapitalAmt, wFxRate, wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
	--),
	cteAllCustWinLossStaff AS (
		SELECT RowID, wStatus, wFollowBy, wCustWinLossTranRID, wStartDt FROM RollsMary.dbo.eCustWinLossStaff AS ect WITH (NOLOCK)
		UNION ALL
		SELECT RowID, wStatus, wFollowBy, wCustWinLossTranRID, wStartDt FROM RollsMary.arch.vwCustWinLossStaff AS vct WITH (NOLOCK)		
		UNION ALL
		SELECT RowID, wStatus, wFollowBy, wCustWinLossTranRID, wStartDt FROM RollsMary_Offline.dbo.eCustWinLossStaff AS ect WITH (NOLOCK)
		UNION ALL
		SELECT RowID, wStatus, wFollowBy, wCustWinLossTranRID, wStartDt FROM RollsMary_Offline.arch.vwCustWinLossStaff AS vct WITH (NOLOCK)		
	),
	cteAllWriteCustWinLossTran AS (
		SELECT RowID, wRollTranNo, wCurrCode, wCompNo, wCageCodeIn, wDate, wCapitalAmt, wCapitalRemark, wLeaveRemark, wCustRemark,
		wLikeRemark, wStartTime, wEndTime, wWinLoss, wFxRate, wTableCodeIn, wRealEndTime, wRealStartTime, wOperateType, wPlayType,
		wStatus, wRemark, wUpdBy, wUpdDt, wCustomerRid, wRollingAmt, wBatchNo, wAgentType, wSeatType, wRouteSessionID, wRouteUsrID,
		(CASE WHEN ISNULL(ecwlt.wRelateCustWLTranRID,0)=0 THEN RowID ELSE ecwlt.wRelateCustWLTranRID END) AS wRelateCustWLTranRID, wSMSRemark, wMDAgentType,
		wOpenSMSStatus
		FROM RollsMary_Offline.dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
		UNION ALL
		SELECT RowID, wRollTranNo, wCurrCode, wCompNo, wCageCodeIn, wDate, wCapitalAmt, wCapitalRemark, wLeaveRemark, wCustRemark,
		wLikeRemark, wStartTime, wEndTime, wWinLoss, wFxRate, wTableCodeIn, wRealEndTime, wRealStartTime, wOperateType, wPlayType,
		wStatus, wRemark, wUpdBy, wUpdDt, wCustomerRid, wRollingAmt, wBatchNo, wAgentType, wSeatType, wRouteSessionID, wRouteUsrID,
		(CASE WHEN ISNULL(vcwlt.wRelateCustWLTranRID,0)=0 THEN RowID ELSE vcwlt.wRelateCustWLTranRID END) AS wRelateCustWLTranRID,wSMSRemark, wMDAgentType,
		wOpenSMSStatus
		FROM RollsMary_Offline.arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK) WHERE @sUseArcheCustWinLossTran = 'Y'
	),
	cteAllReadCustWinLossTran AS (
		SELECT ecwlt.RowID, ecwlt.wRollTranNo, ecwlt.wCurrCode, ecwlt.wCompNo, ecwlt.wCageCodeIn, ecwlt.wDate, ecwlt.wCapitalAmt, ecwlt.wCapitalRemark, ecwlt.wLeaveRemark, ecwlt.wCustRemark,
		ecwlt.wLikeRemark, ecwlt.wStartTime, ecwlt.wEndTime, ecwlt.wWinLoss, ecwlt.wFxRate, ecwlt.wTableCodeIn, ecwlt.wRealEndTime, ecwlt.wRealStartTime, ecwlt.wOperateType, ecwlt.wPlayType,
		ecwlt.wStatus, ecwlt.wRemark, ecwlt.wUpdBy, ecwlt.wUpdDt, ecwlt.wCustomerRid, ecwlt.wRollingAmt, ecwlt.wBatchNo, ecwlt.wAgentType, ecwlt.wSeatType, ecwlt.wRouteSessionID, ecwlt.wRouteUsrID,
		(CASE WHEN ISNULL(ecwlt.wRelateCustWLTranRID,0)=0 THEN ecwlt.RowID ELSE ecwlt.wRelateCustWLTranRID END) AS wRelateCustWLTranRID, ecwlt.wSMSRemark, ecwlt.wMDAgentType, 
		ecwlt.wOpenSMSStatus
		FROM RollsMary.dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
		LEFT JOIN cteAllWriteCustWinLossTran wcwlt ON wcwlt.RowID = ecwlt.RowID
		WHERE wcwlt.RowID IS NULL
		UNION ALL
		SELECT vcwlt.RowID, vcwlt.wRollTranNo, vcwlt.wCurrCode, vcwlt.wCompNo, vcwlt.wCageCodeIn, vcwlt.wDate, vcwlt.wCapitalAmt, vcwlt.wCapitalRemark, vcwlt.wLeaveRemark, vcwlt.wCustRemark,
		vcwlt.wLikeRemark, vcwlt.wStartTime, vcwlt.wEndTime, vcwlt.wWinLoss, vcwlt.wFxRate, vcwlt.wTableCodeIn, vcwlt.wRealEndTime, vcwlt.wRealStartTime, vcwlt.wOperateType, vcwlt.wPlayType,
		vcwlt.wStatus, vcwlt.wRemark, vcwlt.wUpdBy, vcwlt.wUpdDt, vcwlt.wCustomerRid, vcwlt.wRollingAmt, vcwlt.wBatchNo, vcwlt.wAgentType, vcwlt.wSeatType, vcwlt.wRouteSessionID, vcwlt.wRouteUsrID,
		(CASE WHEN ISNULL(vcwlt.wRelateCustWLTranRID,0)=0 THEN vcwlt.RowID ELSE vcwlt.wRelateCustWLTranRID END) AS wRelateCustWLTranRID, vcwlt.wSMSRemark, vcwlt.wMDAgentType,
		vcwlt.wOpenSMSStatus
		FROM RollsMary.arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)
		LEFT JOIN cteAllWriteCustWinLossTran wcwlt ON wcwlt.RowID = vcwlt.RowID
		WHERE wcwlt.RowID IS NULL
		AND @sUseArcheCustWinLossTran = 'Y'
	),
	cteAllCustWinLossTran AS (
		SELECT RowID, wRollTranNo, wCurrCode, wCompNo, wCageCodeIn, wDate, wCapitalAmt, wCapitalRemark, wLeaveRemark, wCustRemark,
		wLikeRemark, wStartTime, wEndTime, wWinLoss, wFxRate, wTableCodeIn, wRealEndTime, wRealStartTime, wOperateType, wPlayType,
		wStatus, wRemark, wUpdBy, wUpdDt, wCustomerRid, wRollingAmt, wBatchNo, wAgentType, wSeatType, wRouteSessionID, wRouteUsrID,
		wRelateCustWLTranRID, wSMSRemark, wMDAgentType, wOpenSMSStatus
		FROM cteAllWriteCustWinLossTran 
		UNION ALL
		SELECT RowID, wRollTranNo, wCurrCode, wCompNo, wCageCodeIn, wDate, wCapitalAmt, wCapitalRemark, wLeaveRemark, wCustRemark,
		wLikeRemark, wStartTime, wEndTime, wWinLoss, wFxRate, wTableCodeIn, wRealEndTime, wRealStartTime, wOperateType, wPlayType,
		wStatus, wRemark, wUpdBy, wUpdDt, wCustomerRid, wRollingAmt, wBatchNo, wAgentType, wSeatType, wRouteSessionID, wRouteUsrID,
		wRelateCustWLTranRID,wSMSRemark, wMDAgentType, wOpenSMSStatus
		FROM cteAllReadCustWinLossTran
	),
	cteWinLossTran
	AS (
		SELECT ecwlt.*, (SELECT a2.wCName + ' '
					FROM RollsMary.dbo.mAgent a2 WHERE ((a2.wtype ='AGENT' AND a.wAgentCodeIn = a2.wAgentCodeIn )
					OR (a.wAgentCodeIn = a2.wUpLvlAgentCodeIn AND a2.wType = 'AUTH')) AND a2.wStatus='A'
					AND SUBSTRING(CONVERT(VARCHAR(10), a2.wBirthDate, 112),5,4) = SUBSTRING(CONVERT(VARCHAR(10), @pDate, 112),5,4)  --'0328'
					FOR XML PATH('')) AS wBCName
		FROM cteAllCustWinLossTran ecwlt 
		INNER JOIN RollsMary.dbo.mCustomer mc ON ecwlt.wCustomerRid = mc.RowID
		LEFT JOIN cteAllRollTran AS rt WITH (NOLOCK)
		ON ecwlt.wRollTranNo = rt.wTranNo
		LEFT JOIN RollsMary.dbo.mAgent AS a WITH (NOLOCK)
		ON rt.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN RollsMary.dbo.mCompany AS c WITH (NOLOCK)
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
		FROM RollsMary.dbo.eCustWinLossTableStaff ecwlts
		INNER JOIN RollsMary.dbo.mUsr mu
			ON mu.RowID = ecwlts.wFollowBy
		INNER JOIN RollsMary.dbo.mTable mt
			ON mt.RowID = ecwlts.wTableRID
		WHERE  ecwlts.wStatus = 'O'
	),
	cteTripDtl AS 
	(
		SELECT etd.RowID,etd.wTripRid,etd.wTableName,etd.wTableRid,etd.wStatus
		FROM RollsMary.dbo.eTripDtl etd
		WHERE etd.wStatus = 'A' AND etd.wTableName = 'eCustWinLossTran'
		UNION ALL
		SELECT arch.RowID, arch.wTripRid,arch.wTableName,arch.wTableRid,arch.wStatus
		FROM RollsMary.arch.vwTripDtl arch
		WHERE arch.wStatus = 'A' AND arch.wTableName = 'eCustWinLossTran'
	)
	, cteTrip AS
	(
		SELECT et.RowID,et.wAgentCodeIn,et.wTripTitle,et.wLocationGrp,et.wStartDateTime,et.wEndDateTime,et.wType,et.wTripType,et.wRemark,et.wStatus 
		FROM  RollsMary.dbo.eTrip AS et WITH (NOLOCK)
		WHERE et.wStatus = 'A'
	    UNION ALL
	    SELECT vt.RowID,vt.wAgentCodeIn,vt.wTripTitle,vt.wLocationGrp,vt.wStartDateTime,vt.wEndDateTime,vt.wType,vt.wTripType,vt.wRemark,vt.wStatus 
		FROM RollsMary.arch.vwTrip AS vt WITH (NOLOCK) 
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
 	   FROM RollsMary.dbo.mCustomerMemberClub AS c
 	   INNER JOIN RollsMary.dbo.mLookUp l ON l.wType = 'MEMBERSHIP_CLUB'
 						  AND c.wMemberClubRID = l.wSeqNo
 	   INNER JOIN RollsMary.dbo.mCompMemberClub comp ON comp.wCode = l.wCode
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
     ), cteAllCustWinLossDtl AS (
		 SELECT RowID, wCustWinLossTranRID, wSeatID FROM RollsMary.dbo.eCustWinLossDtl
		 UNION ALL
		 SELECT RowID, wCustWinLossTranRID, wSeatID FROM RollsMary_Offline.dbo.eCustWinLossDtl
	 ), cteAllCustWinLossDtl_Draft AS (
		SELECT RowID, wCustWinLossTranRID, wStatus, wTableAmt_IPad, wCapitalRemark_IPad, wLeaveRemark_IPad FROM RollsMary.dbo.eCustWinLossDtl_Draft
		UNION ALL
		SELECT RowID, wCustWinLossTranRID, wStatus, wTableAmt_IPad, wCapitalRemark_IPad, wLeaveRemark_IPad FROM RollsMary_Offline.dbo.eCustWinLossDtl_Draft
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
			INNER JOIN RollsMary.dbo.mUsr flwmu ON flw.wFollowBy = flwmu.RowID
			WHERE (flw.wStatus = 'O' OR flw.wStatus = 'C' OR flw.wStatus = 'S') AND flw.wCustWinLossTranRID = cwt.RowID
			ORDER BY flw.wStartDt DESC) AS wFollower,
		(SELECT TOP 1 flwmu.wCName
			FROM cteAllCustWinLossStaff flw 
			INNER JOIN RollsMary.dbo.mUsr flwmu ON flw.wFollowBy = flwmu.RowID
			WHERE (flw.wStatus = 'P' OR flw.wStatus = 'E') AND flw.wCustWinLossTranRID = cwt.RowID) AS wPendingFollower,
		ctf.wFollowByCName AS wTableFollowByCName,
		(CASE WHEN ISNULL(ctd.wTripRid, 0) = 0 THEN 'N' ELSE 'Y' END) AS wIsTrip,
		 ISNULL(ctd.wTripRid, 0) AS wTripRid,
		 CAST('' AS VARCHAR(100)) AS wMemberClubID,
		 ISNULL(draft.wStatus,cwt.wStatus) AS wIpadStatus,
		 ISNULL(draft.wTableAmt_IPad,0) AS wTableAmt_IPad,
		 ISNULL(draft.wCapitalRemark_IPad, '') AS wCapitalRemark_IPad,
		 ISNULL(draft.wLeaveRemark_IPad, '') AS wLeaveRemark_IPad,
		 ISNULL(cwtrl.wRealStartTime,cwt.wRealStartTime) AS wFirstRealStartTime,
		 ISNULL(gvc.wMemberClubID, '') AS wVIPCard,
		 cwt.wOpenSMSStatus
	FROM cteWinLossTran AS cwt
	LEFT OUTER JOIN cteAllCustWinLossDtl AS ecwld
		ON cwt.RowID = ecwld.wCustWinLossTranRID
	LEFT OUTER JOIN cteAllRollTran AS rt
		ON cwt.wRollTranNo = rt.wTranNo
	LEFT OUTER JOIN RollsMary.dbo.mAgent AS a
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
	LEFT OUTER JOIN RollsMary.dbo.mUsr AS u WITH (NOLOCK)
		ON u.RowID = cwt.wUpdBy
	LEFT OUTER JOIN RollsMary.dbo.mCompany AS c WITH (NOLOCK)
		ON c.wCompNo = cwt.wCompNo
	LEFT OUTER JOIN RollsMary.dbo.mCustomer AS mc
		ON cwt.wCustomerRid = mc.RowID
	LEFT OUTER JOIN RollsMary.dbo.mTable AS d WITH (NOLOCK)
		ON d.wTableCodeIn = cwt.wTableCodeIn
	LEFT OUTER JOIN RollsMary.dbo.eOperateTranDtl AS otd
		ON otd.wRollTranNo = rt.wTranNo
	LEFT OUTER JOIN RollsMary.dbo.eRollTranDtlBPlay AS rbp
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
	LEFT OUTER JOIN RollsMary.dbo.mLookUp mlu
		ON mlu.wSeqNo = d.wGameRid  AND mlu.wType = 'GameType' AND mlu.wActive='Y' 
	LEFT JOIN cteTableFollower ctf
		ON ctf.wTableCodeIn = cwt.wTableCodeIn
	LEFT JOIN cteTripDtl ctd 
		ON cwt.wRelateCustWLTranRID = ctd.wTableRid AND ctd.wTableName = 'eCustWinLossTran'
	LEFT JOIN  cteTrip ct
		ON ct.RowID = ctd.wTripRid
	LEFT JOIN cteAllCustWinLossDtl_Draft AS draft		--	Task #38388 場面app修改ver3_場面List (RollsMary) 加上IPAD狀態 20171011
		ON draft.wCustWinLossTranRID = cwt.RowID
     LEFT JOIN cteGroupedVIPCard AS gvc
	     ON gvc.wAgentCodeIn = rt.wAgentCodeIn AND gvc.wCustomerRID = cwt.wCustomerRid AND gvc.wCompNo = cwt.wCompNo
	 LEFT JOIN cteAllCustWinLossTran cwtrl ON cwtrl.RowID = cwt.wRelateCustWLTranRID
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
