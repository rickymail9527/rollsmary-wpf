SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetCustWinLoss_PLACE] (
/*
	版面：場面app, 場面->新增客人/修改客人
	2020-04-17 修改for xml格式

	EXEC [spq].[GetCustWinLoss_PLACE] '',NULL, '', 20, 1
*/
	@pLineGrp NVARCHAR(10),
	@pRowID BIGINT,
	@pCurrCode VARCHAR(3),
	@pPageSize INT = 20,
	@pPageNum INT = 1
	)
AS
BEGIN
	SET NOCOUNT ON;

	/* 
		***** 
		留意返 ... 
		[spa].[SetCustWinLossTranForTable] 會call這個sp, 記住記住加column要加返果邊 !!!

		by Nick
		*****
	*/

	/*
	DECLARE @RTN table(
			RowID bigint not null,
			wCompLocation varchar(50),
			wCompLocationGrp varchar(50),
			wCompNo int not null,
			wCageCodeIn varchar(50),
			wRollTranNo varchar(50),
			wDate datetime not null,
			wCustName nvarchar(50),
			wIDNo varchar(50),
			wIDType varchar(50),
			wIsCertification varchar(1),
			wCapitalAmt decimal(18,4),
			wCapitalRemark nvarchar(500),
			wLeaveRemark nvarchar(500),
			wCustRemark nvarchar(500),
			wLikeRemark nvarchar(500),
			wStartTime datetime2,
			wEndTime datetime2,
			wWinLoss decimal(18,4),
			wWinLossHKD decimal(18,4),
			wTableCodeIn bigint,
			wRealStartTime datetime2,
			wCurrCode varchar(15),
			wFxRate numeric(18,4),
			wOperateType varchar(30),
			wPlayType varchar(30),
			wRealEndTime datetime2,
			wStatus char(1),
			wRemark nvarchar(500),
			wUpdBy bigint,
			wUpdDt datetime2,			
			wAgentCodeIn varchar(30),
			wAgentCode varchar(30),
			wCardCode nvarchar(30),
			wLineGrp nvarchar(30),
			wViewGrp nvarchar(30),
			wAgentCName nvarchar(30),
			wAgentEName varchar(30),
			wAgentNickName nvarchar(30),
			wCreateDate datetime2,
			wAccountType varchar(30),
			wSort1 nvarchar(30),
			wSort2 nvarchar(30),
			wSort3 nvarchar(30),
			wMthInterestAmt numeric(18,4),
			wShareAmt numeric(18,4),
			wStoreCashChip numeric(18,4),
			wCustomerRid bigint,
			wAgentStaffName nvarchar(30),
			wUpdByCName nvarchar(30),
			wUsrId varchar(30),
			wCompCName nvarchar(30),
			wRollingAmt numeric(18,4),
			wBatchNo varchar(30),
			wAgentCode_Display nvarchar(30),
			wTableCName nvarchar(30),
			wRoomCName nvarchar(30),
			wEliteCodeIn varchar(30),
			wIsOperateTran varchar(1),
			wTranNo varchar(30),
			wOperateTranDtlRID BIGINT,
			wOpStatusOperate VARCHAR(5),
			wOpStatusPlace VARCHAR(5),
			wOpAmount NUMERIC(18,4),
			wOpRolling NUMERIC(18,4),
			wOpWinLoss NUMERIC(18,4),
			wRouteUsrID VARCHAR(30),
			wRouteSessionID VARCHAR(30),
			wRefNoBPlay VARCHAR(30),
			wBPlaySeqNo int,
			wAgentType VARCHAR(30),
			wMDAgentType VARCHAR(30),
			wChipCode VARCHAR(30),
			wSeatID int,
			wRollTranRollingAmt numeric(18,4),
			wRelateCustWLTranRID bigint,
			wGameCName varchar(30),
			wGameRid bigint,
			wIsShareGame varchar(1),
			wIsGambleTableUp varchar(1),
			wGambleTableUpAmt numeric(18,4),
			wPotentialSMS varchar(1),
			wSeatType VARCHAR(30),
			wOccupiedTable varchar(1),
			wSMSRemark VARCHAR(500),
			wShowSMSRemark varchar(1),
			wIpadRemark VARCHAR(500),
			wIpadWinLoss numeric(18,4),
			wIpadStatus varchar(1),
			wIpadEndTime datetime2,
			wIpadCapitalRemark nVARCHAR(500),
			wIpadLeaveRemark nVARCHAR(500),
			wIpadTableAmount numeric,
			wFollower nVARCHAR(30),
			wOpenSMSStatus varchar(1),
			wCnt INT,
			wLastRowID bigint,
			wLastStatus varchar(1),
			wLastPotentialSMS varchar(1)
	)


	select * from @RTN 
	return
	--*/


	DECLARE @sOpNewDbFlow  VARCHAR(1);
	SET @sOpNewDbFlow =  RollsMary.dbo.fnGetIsOpNewDbFlow();


		------- ecustwinlosstran to SUNERP.PitTran
	


-----
	/*
	  --取得營運是否用New Db Flow，用於Check RollsMary用到的Operate table是否用New Db
	   --Y 取得Operate table的值返回NULL，讓ViewModel層根據相關的Key從RollsMary_Operate db取得.
	  --N 直接Join Operate相關的table
	*/

	DECLARE @sFollowStaff nvarchar(30) = ''
	/* 
	;WITH cteAllCustWinLossStaff AS (
		SELECT RowID, wStatus, wFollowBy, wCustWinLossTranRID, wStartDt FROM RollsMary.dbo.eCustWinLossStaff AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wStatus, wFollowBy, wCustWinLossTranRID, wStartDt FROM RollsMary.arch.vwCustWinLossStaff AS vct WITH (nolock)
	)
	SELECT TOP 1 @sFollowStaff = flwmu.wCName
	FROM cteAllCustWinLossStaff flw 
	INNER JOIN RollsMary.dbo.mUsr flwmu ON flw.wFollowBy = flwmu.RowID
	WHERE (flw.wStatus = 'O' OR flw.wStatus = 'C' OR flw.wStatus = 'S') AND flw.wCustWinLossTranRID = @pRowID
	ORDER BY flw.wStartDt DESC
	  */
	--Get Currency Rate------------------------------------------------------
	Declare @pYearMth varchar(6)=''
	Declare @sCutOffDate Datetime
	Declare @pYear varchar(4),@pMonth varchar(2)
		
	-- Get Current Date of Shift
	Set @sCutOffDate = CONVERT(date, Getdate())

	SET @pYearMth = convert(varchar(4),Year(@sCutOffDate)) + right('0' + cast(month(@sCutOffDate) as varchar(2)),2);
	
	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3)
		,wCName NVARCHAR(30)
		,wEName VARCHAR(30)
		,wFxRate DECIMAL(18,6)
		,wFxRateDivide DECIMAL(18,6)
		,wFxRate_Mth DECIMAL(18,6)
		,wFxRateDivide_Mth DECIMAL(18,6)
		,wToCurrCode VARCHAR(3)
		,wCurrCodeAvailable CHAR(1)
	)

	INSERT INTO #tmpCurrRate   
	SELECT * FROM  RollsMary.[dbo].[fnGetCurrList_All]('', 'HKD', @pYearMth, '');

	;WITH cteAgentBal
	AS (
		SELECT mab.wAgentCodeIn,
			mab.wCurrCode,
			SUM(mab.wStoreCashChip) AS wStoreCashChip,
			SUM(mab.wMthInterestAmt) AS wMthInterestAmt
		FROM  RollsMary.dbo.mAgentBal AS mab
		INNER JOIN  RollsMary.dbo.mCompany AS mc
			ON mab.wCompNo = mc.wCompNo
		GROUP BY mab.wAgentCodeIn,
			mab.wCurrCode
		),
	cteAllRollTran AS
	(
		SELECT wAgentCodeIn, wTranNo, wRolling, wChipCode, wCardCode, wCurrCode, wRefNoOperate, wRefNoBPlay, wIsOperateTran, wAgentStaffName FROM  RollsMary.arch.vwRollTran WITH (NOLOCK)
		UNION ALL
		SELECT wAgentCodeIn, wTranNo, wRolling, wChipCode, wCardCode, wCurrCode, wRefNoOperate, wRefNoBPlay, wIsOperateTran, wAgentStaffName FROM  RollsMary.dbo.eRollTran WITH (NOLOCK)
	),
	cteAllBPlayTranDtl AS
	(
		  SELECT RowID, wSeqNo FROM  RollsMary.dbo.eBPlayTranDtl AS ebptd
		  UNION ALL
		  SELECT RowID, wSeqNo FROM  RollsMary.arch.vwBPlayTranDtl AS vbptd
	),
	cteAllCreditTran AS (
		SELECT ect.wCurrCode, ect.RowID, ect.wCapitalAmt, ect.wAgentCodeIn, ect.wStatus FROM  RollsMary.dbo.eCreditTran AS ect WITH (NOLOCK)
		-- UNION ALL
		-- SELECT vct.wCurrCode, vct.RowID, vct.wCapitalAmt, vct.wAgentCodeIn, vct.wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
	),
	cteSumAllCapitalAmountLst AS ( 
		SELECT wAgentCodeIn, SUM(wCapitalAmt * curr.wFxRate) AS amt FROM cteAllCreditTran
		LEFT JOIN
		#tmpCurrRate curr
		ON cteAllCreditTran.wCurrCode = curr.wCurrCode
		WHERE wStatus = 'O'
		GROUP BY wAgentCodeIn
	),
	ctePitTranCapitalAmt AS (
		SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
		FROM  dbo.PitTranCapital  ptc 
		WHERE ptc.RecType='Capital'
		AND ptc.RecStatus = 'A'
		AND 
		(@pRowID IS NULL OR ptc.PitTranRID = @pRowID)
		GROUP BY ptc.PitTranRID
	),
	ctePitTranLevelAmt AS (
		SELECT ptc.PitTranRID,SUM(ptc.amt) AS LeaveAmt   
		FROM  dbo.PitTranCapital  ptc 
		WHERE ptc.RecType='Leave'
		AND ptc.RecStatus = 'A'
		AND 
		(@pRowID IS NULL OR ptc.PitTranRID = @pRowID)
		GROUP BY ptc.PitTranRID
	),
	ctePitTranSummary AS (
		SELECT pt.RowID, (ISNULL(ptl.LeaveAmt,0)- ISNULL(ptc.CapitalAmt,0)) AS WinLoss, ptr.Rolling, ptc.CapitalAmt
		FROM dbo.PitTran pt WITH (NOLOCK)
		LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
		LEFT JOIN  ctePitTranCapitalAmt ptc  ON ptc.PitTranRID = pt.RowID
		LEFT JOIN  ctePitTranLevelAmt ptl ON ptl.PitTranRID = pt.RowID
		WHERE 
		pt.RecStatus <> 'D'
		AND 
		(@pRowID IS NULL OR pt.RowID = @pRowID)
	),
	cteAllCustWinLossTran AS (		
		
		SELECT DISTINCT pt.RowID AS RowID,pt.CompNo AS wCompNo, pt.CageCodeIn AS wCageCodeIn, pt.RollTranNo AS wRollTranNo, pt.PitDate AS wDate,	ptsy.CapitalAmt AS wCapitalAmt,'' AS wCapitalRemark,
			'' AS wLeaveRemark,'' AS wLikeRemark ,ct.CustRemark AS wCustRemark,pt.CheckInDT AS wStartTime ,pt.CheckOutDT as wEndTime, ptsy.WinLoss AS wWinLoss,pt.FxRate AS wFxRate,pts.SeatType AS wSeatType,
			 pts.TableRID AS  wTableCodeIn, pt.CheckOutDT AS wRealEndTime,  pt.CheckInDT AS wRealStartTime, pt.CurrCode AS wCurrCode,pt.OperateType AS wOperateType, pt.PlayType AS wPlayType,
			 pt.RecStatus AS wStatus,pt.UpdBy as wUpdBy,pt.UpdDT as wUpdDt, pt.AgentType AS wAgentType,ptc.ReferRID as wCustomerRid,ptsy.Rolling as wRollingAmt,'' AS wBatchNo,'' AS wRouteSessionID,
			 pt.RouteUsrID as wRouteUsrID,pt.Remark as wRemark,pt.RowID AS wRelateCustWLTranRID,'' AS wIsShareGame,pts.IsTableUp AS wIsGambleTableUp,pts.TableUpAmt AS wGambleTableUpAmt,
			 ptsms.PotentialSMS AS wPotentialSMS,OccupiedTable AS wOccupiedTable,pt.SMSRemark AS wSMSRemark,'' AS wShowSMSRemark,pt.MDAgentType AS wMDAgentType,'' as wOpenSMSStatus,ptc.CustType AS CustType,
			 (CASE WHEN ptc.CustType IN ('OWNER','AUTH','BOSS') THEN ma.wCName WHEN ptc.CustType = 'CUST' THEN ct.CustName WHEN ptc.CustType  ='TELBCUST' THEN mcust.wTelbCustomerID ELSE ptc.CustName END) AS CustName
		FROM dbo.PitTran AS pt WITH (NOLOCK)		
		LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON (ptc.PitTranRID=pt.RowID AND ptc.IsCust = 'Y')
		INNER JOIN ctePitTranSummary ptsy ON ptsy.RowID=pt.RowID 
		inner JOIN PitTranSeat pts ON pts.PitTranRID=pt.RowID AND pts.RecStatus='A' 
		left JOIN dbo.Customer ct ON ptc.ReferRID=ct.RowID  AND ptc.CustType = 'CUST' 		
		LEFT JOIN RollsMary.dbo.mAgent AS ma ON ptc.ReferRID=ct.RowID  AND ptc.CustType IN ('OWNER','AUTH','BOSS')
		LEFT JOIN RollsMary.dbo.mCustomer mcust ON ptc.ReferRID = mcust.RowID
		INNER JOIN dbo.PitTranSMS ptsms ON ptsms.PitTranRID = pt.RowID AND ptsms.RecStatus='A'
		WHERE 
		pt.RecStatus <> 'D'
		AND 
		(@pRowID IS NULL OR pt.RowID = @pRowID)
	/*	UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wRollTranNo, wDate, wcteAllCustWinLossDtlCapitalAmt, wCapitalRemark, wLeaveRemark, wLikeRemark,
		wCustRemark, wStartTime, wEndTime, wWinLoss, wFxRate, wTableCodeIn, wRealEndTime, wRealStartTime, wCurrCode,
		wOperateType, wPlayType, wStatus, wUpdBy, wUpdDt, wAgentType, wCustomerRid, wRollingAmt, wBatchNo, wRouteSessionID,
		wRouteUsrID, wRemark, (CASE WHEN ISNULL(vcwlt.wRelateCustWLTranRID,0) = 0 THEN vcwlt.RowID ELSE vcwlt.wRelateCustWLTranRID END) AS wRelateCustWLTranRID, wIsShareGame, wIsGambleTableUp, wGambleTableUpAmt, wPotentialSMS, wSeatType,
		wOccupiedTable, wSMSRemark, wShowSMSRemark, wMDAgentType , wOpenSMSStatus
		FROM  RollsMary.arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)*/
	),	
	cteWinLossTran
	AS (
		SELECT *
		FROM cteAllCustWinLossTran ecwlt
		WHERE ecwlt.wCurrCode = @pCurrCode
			OR @pCurrCode = ''
		),
	cteAllCustWinLossDtl AS (
		SELECT ptr.RowID, pts.SeatID AS wSeatID  , pts.PitTranRID AS wCustWinLossTranRID FROM dbo.PitTranRoll ptr
		INNER JOIN dbo.PitTranSeat AS pts WITH (NOLOCK) ON ptr.PitTranRID=pts.PitTranRID AND pts.RecStatus='A'
	--	UNION ALL
	--	SELECT vct.RowID, vct.wSeatID, vct.wCustWinLossTranRID FROM  RollsMary.arch.vwCustWinLossDtl AS vct WITH (NOLOCK)
	),
	cteAllOperateTranDtl AS (
		  SELECT eotd.RowID, eotd.wStatusOperate, eotd.wStatusPlace, eotd.wAmount, eotd.wRolling, eotd.wWinLoss, eotd.wRollTranNo FROM  RollsMary.dbo.eOperateTranDtl AS eotd
		--   UNION ALL
		--   SELECT votd.RowID, votd.wStatusOperate, votd.wStatusPlace, votd.wAmount, votd.wRolling, votd.wWinLoss, votd.wRollTranNo FROM arch.vwOperateTranDtl AS votd
	),
	cteAllRollTranDtlBPlay AS (
		SELECT ertdbp.wTranNo, ertdbp.wBPlayTranDtlRID FROM  RollsMary.dbo.eRollTranDtlBPlay AS ertdbp
		UNION ALL
		SELECT vrtdbp.wTranNo, vrtdbp.wBPlayTranDtlRID FROM  RollsMary.arch.vwRollTranDtlBPlay AS vrtdbp
	),
	cteAllCustomerID AS (
		
		SELECT 
		ROW_NUMBER()  OVER (PARTITION BY ci.CustomerRID ORDER BY ci.RowID) AS RowNum, 
		ci.CustomerRID,
		ci.IDType,
		ci.IDNo
		FROM cteWinLossTran cwlt
		INNER JOIN dbo.Customer mc 
			ON  cwlt.wCustomerRid = mc.RowID AND cwlt.CustType = 'CUST'
		INNER JOIN dbo.CustomerID ci
			ON ci.CustomerRID = mc.RowID
		WHERE 
			ci.RecStatus = 'A'
			AND 
			( @pRowID IS NULL OR cwlt.RowID = @pRowID)
	),
	cteData
	AS (
		SELECT cwt.RowID,
			c.wLocation AS wCompLocation,
			c.wLocationGrp AS wCompLocationGrp,
			cwt.wCompNo,
			cwt.wCageCodeIn,
			cwt.wRollTranNo,
			cwt.wDate,
			ISNULL(cwt.CustName, N'') AS wCustName,
			caci.IDNo AS wIDNo,
			caci.IDType AS wIDType,
			 'N' AS wIsCertification,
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
			a.wNickName AS wAgentNickName,
			a.wCreateDate,
			a.wAccountType,
			a.wSort1,
			a.wSort2,
			a.wSort3,
			ISNULL(ab.wMthInterestAmt, 0) AS wMthInterestAmt,
			ISNULL(ct.amt, 0) AS wShareAmt,
			ISNULL(ab.wStoreCashChip, 0) AS wStoreCashChip,
			cwt.wCustomerRid,
			rt.wAgentStaffName,
			u.wCName AS wUpdByCName,
			u.wUsrId,
			c.wCName AS wCompCName,
			cwt.wRollingAmt,
			cwt.wBatchNo,
			a.wAgentCode_Display,
			d.wTableCName AS wTableName,
			d.wRoomCName,
			'' AS wEliteCodeIn,
			rt.wIsOperateTran,
			rt.wTranNo,
			(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS BIGINT) ELSE otd.RowID END) AS wOperateTranDtlRID,
			(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS VARCHAR(5)) ELSE otd.wStatusOperate END) AS wOpStatusOperate,
			(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS VARCHAR(5)) ELSE otd.wStatusPlace END) AS wOpStatusPlace,
			(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS NUMERIC(18,4)) ELSE otd.wAmount END) AS wOpAmount,
			(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS NUMERIC(18,4)) ELSE otd.wRolling END) AS wOpRolling,
			(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS NUMERIC(18,4)) ELSE otd.wWinLoss END) AS wOpWinLoss,
			cwt.wRouteUsrID,
			cwt.wRouteSessionID,
			rt.wRefNoBPlay,
			bpd.wSeqNo AS wBPlaySeqNo,
			cwt.wAgentType,
			cwt.wMDAgentType,
			rt.wChipCode,
			cwld.wSeatID,
			rt.wRolling AS wRollTranRollingAmt,
			cwt.wRelateCustWLTranRID,
			--(SELECT game.wCName FROM dbo.mGame game WHERE game.RowID = d.wGameRid) AS wGameCName,
			(SELECT wTitle FROM  RollsMary.dbo.mLookUp WHERE wSeqNo = d.wGameRid AND  wType = 'GameType' AND wActive='Y') AS wGameCName,
			d.wGameRid,
			cwt.wIsShareGame,
			cwt.wIsGambleTableUp,
			cwt.wGambleTableUpAmt,
			ISNULL(cwt.wPotentialSMS,'N') AS wPotentialSMS,
			cwt.wSeatType,
			cwt.wOccupiedTable,
			cwt.wSMSRemark,
			cwt.wShowSMSRemark,
			cwdr.wRemark AS wIpadRemark,
			cwdr.wWinLoss AS wIpadWinLoss,
			cwdr.wStatus AS wIpadStatus,
			cwdr.wEndTime AS wIpadEndTime,
			cwdr.wCapitalRemark_IPad AS wIpadCapitalRemark,
			cwdr.wLeaveRemark_IPad AS wIpadLeaveRemark,
			cwdr.wTableAmt_IPad AS wIpadTableAmount,
			@sFollowStaff AS wFollower,
			cwt.wOpenSMSStatus,
			convert(bigint,0) AS wLastRowID,
			'' AS wLastStatus,
			'' AS wLastPotentialSMS
		FROM cteWinLossTran AS cwt
		LEFT JOIN cteAllCustWinLossDtl cwld
			ON cwld.wCustWinLossTranRID = cwt.RowID
		LEFT OUTER JOIN cteAllRollTran AS rt WITH (NOLOCK)
			ON cwt.wRollTranNo = rt.wTranNo
		LEFT OUTER JOIN  RollsMary.dbo.mAgent AS a
			ON rt.wAgentCodeIn = a.wAgentCodeIn
		LEFT OUTER JOIN cteSumAllCapitalAmountLst ct
			ON rt.wAgentCodeIn = ct.wAgentCodeIn
		LEFT OUTER JOIN  RollsMary.dbo.mUsr AS u WITH (NOLOCK)
			ON u.RowID = cwt.wUpdBy
		LEFT OUTER JOIN  RollsMary.dbo.mCompany AS c WITH (NOLOCK)
			ON c.wCompNo = cwt.wCompNo
		LEFT JOIN cteAllCustomerID caci
			ON caci.CustomerRID = cwt.wCustomerRid AND caci.RowNum = 1
		LEFT OUTER JOIN  RollsMary.dbo.mTable AS d WITH (NOLOCK)
			ON d.wTableCodeIn = cwt.wTableCodeIn
		LEFT OUTER JOIN cteAgentBal AS ab
			ON rt.wAgentCodeIn = ab.wAgentCodeIn
				AND rt.wCurrCode = ab.wCurrCode
		LEFT OUTER JOIN cteAllOperateTranDtl AS otd
			ON otd.wRollTranNo = rt.wTranNo
		LEFT OUTER JOIN cteAllRollTranDtlBPlay AS rbp
			ON rbp.wTranNo = rt.wTranNo
		LEFT OUTER JOIN cteAllBPlayTranDtl AS bpd
			ON bpd.RowID = rbp.wBPlayTranDtlRID
		LEFT JOIN  RollsMary.dbo.eCustWinLossDtl_Draft AS cwdr 
			ON cwdr.wCustWinLossTranRID = cwt.RowID
		WHERE (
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
			AND (
				@pRowID IS NULL
				OR cwt.RowID = @pRowID
				)
		),
	cteCnt
	AS (
		SELECT COUNT(cd.RowID) AS wCnt
		FROM cteData cd
	),cteCapitalRemark AS (
			SELECT * FROM dbo.fnGetPitTranCapitalDisplayListbyXml(CAST((SELECT DISTINCT RowID FROM cteData FOR XML PATH('XML'))AS XML) )		
	)
	SELECT  RowID	,
			wCompLocation	,
			wCompLocationGrp	,
			wCompNo	,
			wCageCodeIn	,
			wRollTranNo	,
			wDate	,
			wCustName	,
			wIDNo	,
			wIDType	,
			wIsCertification	,
			wCapitalAmt	,
			CASE WHEN cteRemark.wCapitalRemark IS NOT NULL THEN cteRemark.wCapitalRemark ELSE cd.wCapitalRemark END AS 	 wCapitalRemark	,
			CASE WHEN cteRemark.wLeaveRemark IS NOT NULL THEN cteRemark.wLeaveRemark ELSE cd.wLeaveRemark END AS 	 wLeaveRemark, 	
			wCustRemark	,
			wLikeRemark	,
			wStartTime	,
			wEndTime	,
			wWinLoss	,
			wWinLossHKD	,
			wTableCodeIn	,
			wRealStartTime	,
			wCurrCode	,
			wFxRate	,
			wOperateType	,
			wPlayType	,
			wRealEndTime	,
			wStatus	,
			wRemark	,
			wUpdBy	,
			wUpdDt	,
			wAgentCodeIn	,
			wAgentCode	,
			wCardCode	,
			wLineGrp	,
			wViewGrp	,
			wAgentCName	,
			wAgentEName	,
			wAgentNickName	,
			wCreateDate	,
			wAccountType	,
			wSort1	,
			wSort2	,
			wSort3	,
			wMthInterestAmt	,
			wShareAmt	,
			wStoreCashChip	,
			wCustomerRid	,
			wAgentStaffName	,
			wUpdByCName	,
			wUsrId	,
			wCompCName	,
			wRollingAmt	,
			wBatchNo	,
			wAgentCode_Display	,
			wTableName	,
			wRoomCName	,
			wEliteCodeIn	,
			wIsOperateTran	,
			wTranNo	,
			wOperateTranDtlRID	,
			wOpStatusOperate	,
			wOpStatusPlace	,
			wOpAmount	,
			wOpRolling	,
			wOpWinLoss	,
			wRouteUsrID	,
			wRouteSessionID	,
			wRefNoBPlay	,
			wBPlaySeqNo	,
			wAgentType	,
			wMDAgentType	,
			wChipCode	,
			wSeatID	,
			wRollTranRollingAmt	,
			wRelateCustWLTranRID	,
			wGameCName	,
			wGameRid	,
			wIsShareGame	,
			wIsGambleTableUp	,
			wGambleTableUpAmt	,
			wPotentialSMS	,
			wSeatType	,
			wOccupiedTable	,
			wSMSRemark	,
			wShowSMSRemark	,
			wIpadRemark	,
			wIpadWinLoss	,
			wIpadStatus	,
			wIpadEndTime	,
			wIpadCapitalRemark	,
			wIpadLeaveRemark	,
			wIpadTableAmount	,
			wFollower	,
			wOpenSMSStatus	,
			wLastRowID	,
			wLastStatus	,
			wLastPotentialSMS	,
			CC.wCnt AS wCnt
	FROM cteData cd
	LEFT JOIN cteCapitalRemark  cteRemark ON cd.RowID=cteRemark.PitTranRID
	,cteCnt cc	
	ORDER BY cd.RowID OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY

	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL BEGIN
		DROP TABLE #tmpCurrRate;
	END
	
END
















GO
