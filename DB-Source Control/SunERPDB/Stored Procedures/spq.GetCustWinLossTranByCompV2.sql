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
	@pStatus VARCHAR(1),
	@pCustomerName NVARCHAR(50)
	)
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE @sOpNewDbFlow  VARCHAR(1);
	SET @sOpNewDbFlow =  RollsMary.[dbo].[fnGetIsOpNewDbFlow]();

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDate)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheBPlayTran VARCHAR(1),
			@sUseArcheCustWinLossTran VARCHAR(1),
			@sUseArcheRollTran VARCHAR(1),
		    @sShiftStartTime		DATETIME2(7),
		    @sShiftEndTime			DATETIME2(7)
			;

	SET @sTable = 'eBPlayTran';
	SET @sDateTime = @pDate ;
	EXEC RollsMary.spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheBPlayTran OUTPUT;

	SET @sTable = 'PitTran';
	EXEC RollsMary.spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheCustWinLossTran OUTPUT;

	SET @sTable = 'eRollTran';
	EXEC RollsMary.spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheRollTran OUTPUT;		

	SELECT 		
		@sShiftStartTime = ps.StartDT,
		@sShiftEndTime = ps.EndDT
	FROM dbo.PitShift ps
	WHERE 
		ps.CompNo = @pCompNo
		AND ps.CageCodeIn = @pCageCodeIn
		AND ps.PitDate = @pDate
									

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
	cteAllRollTran AS
	(
		SELECT wAgentCodeIn, wTranNo, wAgentStaffName, wIsOperateTran, wTelbSessionID, wRefNoBPlay, wChipCode, wCardCode, wCurrCode, wShowType FROM RollsMary.arch.vwRollTran WITH (NOLOCK) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		SELECT wAgentCodeIn, wTranNo, wAgentStaffName, wIsOperateTran, wTelbSessionID, wRefNoBPlay, wChipCode, wCardCode, wCurrCode, wShowType FROM RollsMary.dbo.eRollTran WITH (NOLOCK)
	),
	--cteAllCreditTran AS (
	--	SELECT RowID, wAgentCodeIn, wCurrCode, wCapitalAmt, wForeignCapitalAmt, wFxRate, wStatus FROM dbo.eCreditTran AS ect WITH (nolock)
	--	UNION ALL
	--	SELECT RowID, wAgentCodeIn, wCurrCode, wCapitalAmt, wForeignCapitalAmt, wFxRate, wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
	--),
	ctePitTranCapitalAmt AS (
		SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
		FROM  dbo.PitTranCapital  ptc 
		WHERE ptc.RecType='Capital'
		AND ptc.RecStatus = 'A'
		GROUP BY ptc.PitTranRID
	),
	ctePitTranSummary AS (
		SELECT pt.RowID, ptr.WinLoss, ptr.Rolling, ptc.CapitalAmt
		FROM dbo.PitTran pt WITH (NOLOCK)
		LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
		LEFT JOIN  ctePitTranCapitalAmt ptc  ON ptc.PitTranRID = pt.RowID
		WHERE pt.RecStatus <> 'D'
	),
	cteAllCustWinLossTran AS (
			SELECT DISTINCT pt.RowID AS RowID, pt.RollTranNo AS wRollTranNo, pt.CurrCode AS wCurrCode, pt.CompNo AS wCompNo, pt.CageCodeIn AS wCageCodeIn, pt.PitDate AS wDate,
		ptsy.CapitalAmt AS wCapitalAmt,'' AS wCapitalRemark,'' AS wLeaveRemark, ct.CustRemark AS wCustRemark,'' AS wLikeRemark,pt.CheckInDT AS wStartTime,pt.CheckOutDT as wEndTime,ptsy.WinLoss AS wWinLoss,
		pt.FxRate AS wFxRate, pts.TableRID AS  wTableCodeIn, pt.CheckOutDT AS wRealEndTime,  pt.CheckInDT AS wRealStartTime,pt.OperateType AS wOperateType, pt.PlayType AS wPlayType,pt.RecStatus AS wStatus,
		pt.Remark as wRemark,pt.UpdBy as wUpdBy,pt.UpdDT as wUpdDt,ptc.ReferRID as wCustomerRid,ptsy.Rolling as wRollingAmt,'' AS wBatchNo, pt.AgentType AS wAgentType,pts.SeatType wSeatType, '' AS wRouteSessionID,pt.RouteUsrID as wRouteUsrID,	
		--(CASE WHEN ISNULL(ecwlt.wRelateCustWLTranRID,0)=0 THEN pt.RowID ELSE ecwlt.wRelateCustWLTranRID END) AS wRelateCustWLTranRID,
		pt.RowID AS wRelateCustWLTranRID,
		pt.SMSRemark AS wSMSRemark,pt.MDAgentType AS wMDAgentType,'' as wOpenSMSStatus, ISNULL(ma.wCName, ISNULL(ct.CustName,ptc.CustName)) AS CustName
		FROM dbo.PitTran AS pt WITH (NOLOCK)
		LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON (ptc.CustType IN ('CUST','WALKIN') AND ptc.PitTranRID=pt.RowID AND pt.AgentType='AGENT') OR (ptc.PitTranRID=pt.RowID AND pt.AgentType='GAMBLERS')
		INNER JOIN ctePitTranSummary ptsy ON ptsy.RowID=pt.RowID 
		inner JOIN dbo.PitTranSeat pts ON pts.PitTranRID=pt.RowID AND pts.RecStatus='A'
		LEFT JOIN dbo.Customer ct ON ptc.ReferRID=ct.RowID AND ptc.CustType = 'CUST'
		LEFT JOIN RollsMary.dbo.mAgent AS ma ON ptc.ReferRID = ma.RowID AND ptc.CustType IN ('OWNER','AUTH','BOSS')
		--WHERE pt.RecStatus <> 'D'
		WHERE (
			pt.RecStatus = 'A' 
			AND (
				pt.CheckInDT <= @sShiftEndTime -- 個更完結前入場
				OR pt.IsNextShiftCheckIn = 'Y' AND pt.PitDate = @pDate)
			OR (pt.RecStatus = 'T' AND 
				((pt.CheckOutDT >= @sShiftStartTime AND pt.CheckOutDT <= @sShiftEndTime) -- 當日離場
				OR (pt.CheckInDT <= @sShiftStartTime AND pt.CheckOutDT > @sShiftEndTime) -- 已離場 + 當日在場
				OR (pt.CheckInDT >= @sShiftStartTime AND pt.CheckInDT <= @sShiftEndTime) -- 已離場 + 當日入場
				OR (pt.IsNextShiftCheckOut = 'Y' AND pt.CheckOutPitDate = @pDate)	-- 已離場 + 跨更離場, added on 27/05/2019
					)
				)
			)
	),
	cteWinLossTran
	AS (
		SELECT ecwlt.*, (SELECT a2.wCName + ' '
					FROM RollsMary.dbo.mAgent a2 WHERE ((a2.wtype ='AGENT' AND a.wAgentCodeIn = a2.wAgentCodeIn )
					OR (a.wAgentCodeIn = a2.wUpLvlAgentCodeIn AND a2.wType = 'AUTH')) AND a2.wStatus='A'
					AND SUBSTRING(CONVERT(VARCHAR(10), a2.wBirthDate, 112),5,4) = SUBSTRING(CONVERT(VARCHAR(10), @pDate, 112),5,4)  --'0328'
					FOR XML PATH('')) AS wBCName
		FROM cteAllCustWinLossTran ecwlt 	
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
		--AND ecwlt.wDate = @pDate
		AND (
			(ecwlt.CustName LIKE N'%' + @pCustomerName + N'%') OR ISNULL(@pCustomerName,'') = ''
		)
		AND rt.wShowType NOT LIKE '%E%'
		),
	cteTripDtl AS 
	(
		SELECT etd.RowID,etd.wTripRid,etd.wTableName,etd.wTableRid,etd.wStatus
		FROM RollsMary.dbo.eTripDtl etd
		WHERE etd.wStatus = 'A' AND etd.wTableName = 'PitTran'
		UNION ALL
		SELECT arch.RowID, arch.wTripRid,arch.wTableName,arch.wTableRid,arch.wStatus
		FROM RollsMary.arch.vwTripDtl arch
		WHERE arch.wStatus = 'A' AND arch.wTableName = 'PitTran'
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
     ), cteResult AS (
	SELECT cwt.RowID,
		c.wLocation AS wCompLocation,
		c.wLocationGrp AS wCompLocationGrp,
		cwt.wCompNo,
		cwt.wCageCodeIn,
		cwt.wRollTranNo,
		cwt.wDate,
		ISNULL(cwt.CustName, N'') AS wCustName,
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
		'' AS wEliteCodeIn,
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
		pts.SeatID AS wSeatID,
		--ISNULL(mae.wMarketLevelType, 'EMPTY') AS wMarketLevelType,
		--(SELECT game.wCName FROM dbo.mGame game WHERE game.RowID = d.wGameRid AND game.wStatus = 'A') AS wGameCName,
		--(SELECT game.wName FROM dbo.mGame game WHERE game.RowID = d.wGameRid AND game.wStatus = 'A') AS wGameName,
		ISNULL(mlu.wTitle,'')  AS wGameCName,
		ISNULL(mlu.wCode,'')  AS wGameName,
		d.wGameRid,
		cwt.wBCName,
		'' AS wFollowStatus,
		'N' AS wShowFollow,
		'' AS wFollower,
		'' AS wPendingFollower,
		'' AS wTableFollowByCName,
		(CASE WHEN ISNULL(ctd.wTripRid, 0) = 0 THEN 'N' ELSE 'Y' END) AS wIsTrip,
		 ISNULL(ctd.wTripRid, 0) AS wTripRid,
		 CAST('' AS VARCHAR(100)) AS wMemberClubID,
		 'A' AS wIpadStatus,
		 0 AS wTableAmt_IPad,
		 '' AS wCapitalRemark_IPad,
		 '' AS wLeaveRemark_IPad,
		 cwt.wRealStartTime AS wFirstRealStartTime,
		 ISNULL(gvc.wMemberClubID, '') AS wVIPCard,
		 cwt.wOpenSMSStatus
	FROM cteWinLossTran AS cwt
	LEFT OUTER JOIN dbo.PitTranSeat pts
		ON cwt.RowID = pts.PitTranRID AND pts.RecStatus='A'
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
	LEFT OUTER JOIN dbo.Customer AS mc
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
	LEFT OUTER JOIN RollsMary.dbo.mLookUp mlu
		ON mlu.wSeqNo = d.wGameRid  AND mlu.wType = 'GameType' AND mlu.wActive='Y' 
	LEFT JOIN cteTripDtl ctd 
		ON cwt.wRelateCustWLTranRID = ctd.wTableRid AND ctd.wTableName = 'PitTran'
	LEFT JOIN  cteTrip ct
		ON ct.RowID = ctd.wTripRid
     LEFT JOIN cteGroupedVIPCard AS gvc
	     ON gvc.wAgentCodeIn = rt.wAgentCodeIn AND gvc.wCustomerRID = cwt.wCustomerRid AND gvc.wCompNo = cwt.wCompNo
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
		--AND cwt.wDate = @pDate
		AND (
			@pStatus = '' OR @pStatus = cwt.wStatus
		)

		--AND mlu.wType = 'GameType' AND mlu.wActive='Y'
	
		),cteCapitalRemark AS (
			SELECT * FROM dbo.fnGetPitTranCapitalDisplayListbyXml(CAST((SELECT DISTINCT RowID FROM cteResult FOR XML PATH('XML'))AS XML) )		
		)
		SELECT 
			RowID,
			wCompLocation,
			wCompLocationGrp,
			wCompNo,
			wCageCodeIn,
			wRollTranNo,
			wDate,
			wCustName,
			wCapitalAmt,
			CASE WHEN cteRemark.wCapitalRemark IS NOT NULL THEN cteRemark.wCapitalRemark ELSE cte.wCapitalRemark END AS wCapitalRemark,
			CASE WHEN cteRemark.wLeaveRemark IS NOT NULL THEN cteRemark.wLeaveRemark ELSE cte.wLeaveRemark END AS wLeaveRemark,
			wCustRemark,
			wLikeRemark,
			wStartTime,
			wEndTime,
			wWinLoss,
			wWinLossHKD,
			wTableCodeIn,
			wRealStartTime,
			wCurrCode,
			wFxRate,
			wOperateType,
			wPlayType,
			wRealEndTime,
			wStatus,
			wRemark,
			wUpdBy,
			wUpdDt,
			wSMSRemark,
			wMDAgentType,
			wAgentCodeIn,
			wAgentCode,
			wCardCode,
			wLineGrp,
			wViewGrp,
			wAgentCName,
			wAgentEName,
			wAgentNickName,
			wCreateDate,
			wAccountType,
			wSort1,
			wSort2,
			wSort3,
			wCustomerRid,
			wAgentStaffName,
			wUpdByCName,
			wCompCName,
			wRollingAmt,
			wBatchNo,
			wAgentCode_Display,
			wTableName,
			wRoomCName,
			wEliteCodeIn,
			wIsOperateTran,
			wOperateTranDtlRID,
			wOpStatusOperate,
			wOpStatusPlace,
			wOpAmount,
			wOpRolling,
			wOpWinLoss,
			wRouteUsrID,
			wRouteSessionID,
			wRefNoBPlay,
			wBPlaySeqNo,
			wBPlayRatio,
			wBPlayCapLimitAmt,
			wAgentType,
			wChipCode,
			wSeatType,
			wSeatID	,
			wGameCName,
			wGameName,
			wGameRid,
			wBCName,
			CAST(wFollowStatus AS CHAR(1)) AS wFollowStatus,
			wShowFollow,
			wFollower,
			wPendingFollower,
			wTableFollowByCName,
			wIsTrip,
			wTripRid,
			wMemberClubID,
			CAST(wIpadStatus AS CHAR(1)) AS wIpadStatus,
			wTableAmt_IPad,
			wCapitalRemark_IPad,
			wLeaveRemark_IPad,
			wFirstRealStartTime,
			wVIPCard,
			wOpenSMSStatus	
		 FROM cteResult cte
		 LEFT JOIN cteCapitalRemark cteRemark ON cte.RowID=cteRemark.PitTranRID
		 ORDER BY wStatus DESC,
				wSort1,
				wSort2,
				wSort3
		
		
	
	--FETCH NEXT @pPageSize ROWS ONLY
END














GO
