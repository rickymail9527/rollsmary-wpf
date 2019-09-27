SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustWinLoss_PLACE_Offline] (
/*
	版面：場面app, 場面->新增客人/修改客人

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
			wIsCertification char(1),
			wCapitalAmt decimal(18,4),
			wCapitalRemark nvarchar(500),
			wLeaveRemark nvarchar(500),
			wCustRemark nvarchar(500),
			wLikeRemark nvarchar(500),
			wStartTime datetime2,
			wEndTime datetime2,
			wWinLoss decimal(18,4),
			wWinLossHKD decimal(18,4),
			wTableCodeIn varchar(30),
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
			wIsOperateTran char(1),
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
			wIsShareGame char(1),
			wIsGambleTableUp char(1),
			wGambleTableUpAmt numeric(18,4),
			wPotentialSMS char(1),
			wSeatType VARCHAR(30),
			wOccupiedTable char(1),
			wSMSRemark VARCHAR(500),
			wShowSMSRemark CHAR(1),
			wIpadRemark VARCHAR(500),
			wIpadWinLoss numeric(18,4),
			wIpadStatus char(1),
			wIpadEndTime datetime2,
			wIpadCapitalRemark nVARCHAR(500),
			wIpadLeaveRemark nVARCHAR(500),
			wIpadTableAmount numeric,
			wFollower nVARCHAR(30),
			wOpenSMSStatus CHAR(1),
			wCnt INT,
			wLastRowID bigint,
			wLastStatus char(1),
			wLastPotentialSMS CHAR(1)
	)


	select * from @RTN 
	return
	--*/

	DECLARE @sOpNewDbFlow  VARCHAR(1);
	SET @sOpNewDbFlow =  RollsMary.dbo.fnGetIsOpNewDbFlow();
	/*
	  --取得營運是否用New Db Flow，用於Check RollsMary用到的Operate table是否用New Db
	   --Y 取得Operate table的值返回NULL，讓ViewModel層根據相關的Key從RollsMary_Operate db取得.
	  --N 直接Join Operate相關的table
	*/

	DECLARE @sFollowStaff nvarchar(30) = ''
	;WITH cteAllWriteCustWinLossStaff AS (
		SELECT RowID, wStatus, wFollowBy, wCustWinLossTranRID, wStartDt FROM RollsMary_Offline.dbo.eCustWinLossStaff AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wStatus, wFollowBy, wCustWinLossTranRID, wStartDt FROM RollsMary_Offline.arch.vwCustWinLossStaff AS vct WITH (nolock)
	), cteAllReadCustWinLossStaff AS (
		SELECT ect.RowID, ect.wStatus, ect.wFollowBy, ect.wCustWinLossTranRID, ect.wStartDt FROM RollsMary.dbo.eCustWinLossStaff AS ect WITH (nolock)
		LEFT JOIN cteAllWriteCustWinLossStaff wct ON wct.RowID = ect.RowID
		WHERE wct.RowID IS NULL
		UNION ALL
		SELECT vct.RowID, vct.wStatus, vct.wFollowBy, vct.wCustWinLossTranRID, vct.wStartDt FROM RollsMary.arch.vwCustWinLossStaff AS vct WITH (nolock)
		LEFT JOIN cteAllWriteCustWinLossStaff wct ON wct.RowID = vct.RowID
		WHERE wct.RowID IS NULL
	), cteAllCustWinLossStaff AS (
		SELECT * FROM cteAllWriteCustWinLossStaff
		UNION ALL
		SELECT * FROM cteAllReadCustWinLossStaff
	)
	SELECT TOP 1 @sFollowStaff = flwmu.wCName
	FROM cteAllCustWinLossStaff flw 
	INNER JOIN RollsMary.dbo.mUsr flwmu ON flw.wFollowBy = flwmu.RowID
	WHERE (flw.wStatus = 'O' OR flw.wStatus = 'C' OR flw.wStatus = 'S') AND flw.wCustWinLossTranRID = @pRowID
	ORDER BY flw.wStartDt DESC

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
	SELECT * FROM RollsMary.[dbo].[fnGetCurrList_All]('', 'HKD', @pYearMth, '');

	WITH cteAllWriteRollTran AS (
		SELECT wAgentCodeIn, wTranNo, wRolling, wChipCode, wCardCode, wCurrCode, wRefNoOperate, wRefNoBPlay, wIsOperateTran, wAgentStaffName FROM RollsMary_Offline.arch.vwRollTran WITH (NOLOCK)
		UNION ALL
		SELECT wAgentCodeIn, wTranNo, wRolling, wChipCode, wCardCode, wCurrCode, wRefNoOperate, wRefNoBPlay, wIsOperateTran, wAgentStaffName FROM RollsMary_Offline.dbo.eRollTran WITH (NOLOCK)
	), cteAllReadRollTran AS (
		SELECT vrt.wAgentCodeIn, vrt.wTranNo, vrt.wRolling, vrt.wChipCode, vrt.wCardCode, vrt.wCurrCode, vrt.wRefNoOperate, vrt.wRefNoBPlay, vrt.wIsOperateTran, vrt.wAgentStaffName 
		FROM RollsMary.arch.vwRollTran vrt WITH (NOLOCK)
		LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = vrt.wTranNo
		WHERE wrt.wTranNo IS NULL
		UNION ALL
		SELECT ert.wAgentCodeIn, ert.wTranNo, ert.wRolling, ert.wChipCode, ert.wCardCode, ert.wCurrCode, ert.wRefNoOperate, ert.wRefNoBPlay, ert.wIsOperateTran, ert.wAgentStaffName 
		FROM RollsMary.dbo.eRollTran ert WITH (NOLOCK)
		LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = ert.wTranNo
		WHERE wrt.wTranNo IS NULL
	), cteAllRollTran AS (
		SELECT * FROM cteAllWriteRollTran
		UNION ALL
		SELECT * FROM cteAllReadRollTran
	)
	SELECT * INTO #sAllRollTran FROM cteAllRollTran;
	
	WITH cteAllWriteCustWinLossTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wRollTranNo, wDate, wCapitalAmt, wCapitalRemark, wLeaveRemark, wLikeRemark,
		wCustRemark, wStartTime, wEndTime, wWinLoss, wFxRate, wTableCodeIn, wRealEndTime, wRealStartTime, wCurrCode,
		wOperateType, wPlayType, wStatus, wUpdBy, wUpdDt, wAgentType, wCustomerRid, wRollingAmt, wBatchNo, wRouteSessionID,
		wRouteUsrID, wRemark, (CASE WHEN ISNULL(ecwlt.wRelateCustWLTranRID,0) = 0 THEN ecwlt.RowID ELSE ecwlt.wRelateCustWLTranRID END) AS wRelateCustWLTranRID, wIsShareGame, wIsGambleTableUp, wGambleTableUpAmt, wPotentialSMS, wSeatType,
		wOccupiedTable, wSMSRemark, wShowSMSRemark, wMDAgentType, wOpenSMSStatus
		FROM RollsMary_Offline.dbo.eCustWinLossTran AS ecwlt WITH (nolock)
		WHERE @pCurrCode = '' OR ecwlt.wCurrCode = @pCurrCode
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wRollTranNo, wDate, wCapitalAmt, wCapitalRemark, wLeaveRemark, wLikeRemark,
		wCustRemark, wStartTime, wEndTime, wWinLoss, wFxRate, wTableCodeIn, wRealEndTime, wRealStartTime, wCurrCode,
		wOperateType, wPlayType, wStatus, wUpdBy, wUpdDt, wAgentType, wCustomerRid, wRollingAmt, wBatchNo, wRouteSessionID,
		wRouteUsrID, wRemark, (CASE WHEN ISNULL(wRelateCustWLTranRID,0) = 0 THEN RowID ELSE wRelateCustWLTranRID END) AS wRelateCustWLTranRID, wIsShareGame, wIsGambleTableUp, wGambleTableUpAmt, wPotentialSMS, wSeatType,
		wOccupiedTable, wSMSRemark, wShowSMSRemark, wMDAgentType , wOpenSMSStatus
		FROM RollsMary_Offline.arch.vwCustWinLossTran AS vcwlt WITH (nolock)
		WHERE @pCurrCode = '' OR vcwlt.wCurrCode = @pCurrCode
	), cteAllReadCustWinLossTran AS (
		SELECT ecwlt.RowID, ecwlt.wCompNo, ecwlt.wCageCodeIn, ecwlt.wRollTranNo, ecwlt.wDate, ecwlt.wCapitalAmt, ecwlt.wCapitalRemark, ecwlt.wLeaveRemark, ecwlt.wLikeRemark,
		ecwlt.wCustRemark, ecwlt.wStartTime, ecwlt.wEndTime, ecwlt.wWinLoss, ecwlt.wFxRate, ecwlt.wTableCodeIn, ecwlt.wRealEndTime, ecwlt.wRealStartTime, ecwlt.wCurrCode,
		ecwlt.wOperateType, ecwlt.wPlayType, ecwlt.wStatus, ecwlt.wUpdBy, ecwlt.wUpdDt, ecwlt.wAgentType, ecwlt.wCustomerRid, ecwlt.wRollingAmt, ecwlt.wBatchNo, ecwlt.wRouteSessionID,
		ecwlt.wRouteUsrID, ecwlt.wRemark, (CASE WHEN ISNULL(ecwlt.wRelateCustWLTranRID,0) = 0 THEN ecwlt.RowID ELSE ecwlt.wRelateCustWLTranRID END) AS wRelateCustWLTranRID, ecwlt.wIsShareGame, ecwlt.wIsGambleTableUp, ecwlt.wGambleTableUpAmt, ecwlt.wPotentialSMS, ecwlt.wSeatType,
		ecwlt.wOccupiedTable, ecwlt.wSMSRemark, ecwlt.wShowSMSRemark, ecwlt.wMDAgentType, ecwlt.wOpenSMSStatus
		FROM RollsMary.dbo.eCustWinLossTran AS ecwlt WITH (nolock)		
		LEFT JOIN cteAllWriteCustWinLossTran wcwlt ON wcwlt.RowID = ecwlt.RowID
		WHERE wcwlt.RowID IS NULL
		AND  @pCurrCode = '' OR ecwlt.wCurrCode = @pCurrCode
		UNION ALL
		SELECT vcwlt.RowID, vcwlt.wCompNo, vcwlt.wCageCodeIn, vcwlt.wRollTranNo, vcwlt.wDate, vcwlt.wCapitalAmt, vcwlt.wCapitalRemark, vcwlt.wLeaveRemark, vcwlt.wLikeRemark,
		vcwlt.wCustRemark, vcwlt.wStartTime, vcwlt.wEndTime, vcwlt.wWinLoss, vcwlt.wFxRate, vcwlt.wTableCodeIn, vcwlt.wRealEndTime, vcwlt.wRealStartTime, vcwlt.wCurrCode,
		vcwlt.wOperateType, vcwlt.wPlayType, vcwlt.wStatus, vcwlt.wUpdBy, vcwlt.wUpdDt, vcwlt.wAgentType, vcwlt.wCustomerRid, vcwlt.wRollingAmt, vcwlt.wBatchNo, vcwlt.wRouteSessionID,
		vcwlt.wRouteUsrID, vcwlt.wRemark, (CASE WHEN ISNULL(vcwlt.wRelateCustWLTranRID,0) = 0 THEN vcwlt.RowID ELSE vcwlt.wRelateCustWLTranRID END) AS wRelateCustWLTranRID, vcwlt.wIsShareGame, vcwlt.wIsGambleTableUp, vcwlt.wGambleTableUpAmt, vcwlt.wPotentialSMS, vcwlt.wSeatType,
		vcwlt.wOccupiedTable, vcwlt.wSMSRemark, vcwlt.wShowSMSRemark, vcwlt.wMDAgentType, vcwlt.wOpenSMSStatus
		FROM RollsMary.arch.vwCustWinLossTran AS vcwlt WITH (nolock)
		LEFT JOIN cteAllWriteCustWinLossTran wcwlt ON wcwlt.RowID = vcwlt.RowID
		WHERE wcwlt.RowID IS NULL
		AND  @pCurrCode = '' OR vcwlt.wCurrCode = @pCurrCode
	), cteAllCustWinLossTran AS (
		SELECT * FROM cteAllWriteCustWinLossTran
		UNION ALL
		SELECT * FROM cteAllReadCustWinLossTran
	)
	SELECT * INTO #sAllCustWinLossTran FROM cteAllCustWinLossTran;

	WITH cteAllWriteCustWinLossDtl AS (
		SELECT ect.RowID, ect.wSeatID, ect.wCustWinLossTranRID FROM RollsMary_Offline.dbo.eCustWinLossDtl AS ect WITH (nolock)
		UNION ALL
		SELECT vct.RowID, vct.wSeatID, vct.wCustWinLossTranRID FROM RollsMary_Offline.arch.vwCustWinLossDtl AS vct WITH (nolock)
	), cteAllReadCustWinLossDtl AS (
		SELECT ect.RowID, ect.wSeatID, ect.wCustWinLossTranRID 
		FROM RollsMary.dbo.eCustWinLossDtl AS ect WITH (nolock)
		LEFT JOIN cteAllWriteCustWinLossDtl wct ON wct.RowID = ect.RowID
		WHERE wct.RowID IS NULL
		UNION ALL
		SELECT vct.RowID, vct.wSeatID, vct.wCustWinLossTranRID 
		FROM RollsMary.arch.vwCustWinLossDtl AS vct WITH (nolock)
		LEFT JOIN cteAllWriteCustWinLossDtl wct ON wct.RowID = vct.RowID
		WHERE wct.RowID IS NULL
	), cteAllCustWinLossDtl AS (
		SELECT * FROM cteAllWriteCustWinLossDtl
		UNION ALL
		SELECT * FROM cteAllReadCustWinLossDtl
	)
	SELECT * INTO #sAllCustWinLossDtl FROM cteAllCustWinLossDtl;

	;WITH cteAgentBal
	AS (
		SELECT mab.wAgentCodeIn,
			mab.wCurrCode,
			SUM(mab.wStoreCashChip) AS wStoreCashChip,
			SUM(mab.wMthInterestAmt) AS wMthInterestAmt
		FROM RollsMary.dbo.mAgentBal AS mab
		INNER JOIN RollsMary.dbo.mCompany AS mc
			ON mab.wCompNo = mc.wCompNo
		GROUP BY mab.wAgentCodeIn,
			mab.wCurrCode
		),
	cteAllBPlayTranDtl AS
	(
		  SELECT RowID, wSeqNo FROM RollsMary.dbo.eBPlayTranDtl AS ebptd
		  UNION ALL
		  SELECT RowID, wSeqNo FROM RollsMary.arch.vwBPlayTranDtl AS vbptd
	),
	cteAllCreditTran AS (
		SELECT ect.wCurrCode, ect.RowID, ect.wCapitalAmt, ect.wAgentCodeIn, ect.wStatus FROM RollsMary.dbo.eCreditTran AS ect WITH (nolock)
		-- UNION ALL
		-- SELECT vct.wCurrCode, vct.RowID, vct.wCapitalAmt, vct.wAgentCodeIn, vct.wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
	),
	cteSumAllCapitalAmountLst AS ( 
		select wAgentCodeIn, sum(wCapitalAmt * curr.wFxRate) as amt from cteAllCreditTran
		LEFT JOIN
		#tmpCurrRate curr
		ON cteAllCreditTran.wCurrCode = curr.wCurrCode
		where wStatus = 'O'
		group by wAgentCodeIn
	),

	cteLastCustWinLossRelateMaxDate AS(
		SELECT MAX(ecwlt2.wDate) AS wDate, ecwlt.wRelateCustWLTranRID
		FROM #sAllCustWinLossTran AS ecwlt WITH (nolock)
		INNER JOIN #sAllCustWinLossTran ecwlt2 ON ecwlt2.wRelateCustWLTranRID = ecwlt.wRelateCustWLTranRID
		WHERE ecwlt.RowID = @pRowID
		GROUP BY ecwlt.wRelateCustWLTranRID
	), cteCustWinLossRelate AS (
		SELECT @pRowID AS RowID, ecwlt.RowID AS wLastRowID, ecwlt.wStatus AS wLastStatus, ecwlt.wPotentialSMS AS wLastPotentialSMS
		FROM cteLastCustWinLossRelateMaxDate clcwlrmd 
		INNER JOIN #sAllCustWinLossTran AS ecwlt WITH (nolock) ON clcwlrmd.wRelateCustWLTranRID = ecwlt.wRelateCustWLTranRID AND ecwlt.wDate = clcwlrmd.wDate
	),
	cteWinLossTran
	AS (
		SELECT *
		FROM #sAllCustWinLossTran ecwlt
		WHERE ecwlt.wCurrCode = @pCurrCode
			OR @pCurrCode = ''
		),
	cteAllOperateTranDtl AS (
		  SELECT eotd.RowID, eotd.wStatusOperate, eotd.wStatusPlace, eotd.wAmount, eotd.wRolling, eotd.wWinLoss, eotd.wRollTranNo FROM RollsMary.dbo.eOperateTranDtl AS eotd
		--   UNION ALL
		--   SELECT votd.RowID, votd.wStatusOperate, votd.wStatusPlace, votd.wAmount, votd.wRolling, votd.wWinLoss, votd.wRollTranNo FROM arch.vwOperateTranDtl AS votd
	),
	cteAllRollTranDtlBPlay AS (
		SELECT ertdbp.wTranNo, ertdbp.wBPlayTranDtlRID FROM RollsMary.dbo.eRollTranDtlBPlay AS ertdbp
		UNION ALL
		SELECT vrtdbp.wTranNo, vrtdbp.wBPlayTranDtlRID FROM RollsMary.arch.vwRollTranDtlBPlay AS vrtdbp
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
			ISNULL(mc.wCustCName, N'') AS wCustName,
			mc.wIDNo,
			mc.wIDType,
			ISNULL(mc.wIsCertification, 'N') AS wIsCertification,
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
			mc.wEliteCodeIn,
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
			(SELECT wTitle FROM dbo.mLookUp WHERE wSeqNo = d.wGameRid AND  wType = 'GameType' AND wActive='Y') AS wGameCName,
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
			ccwlr.wLastRowID,
			ccwlr.wLastStatus,
			ccwlr.wLastPotentialSMS
		FROM #sAllCustWinLossTran AS cwt
		LEFT JOIN #sAllCustWinLossDtl cwld
			ON cwld.wCustWinLossTranRID = cwt.RowID
		LEFT OUTER JOIN #sAllRollTran AS rt WITH (NOLOCK)
			ON cwt.wRollTranNo = rt.wTranNo
		LEFT OUTER JOIN dbo.mAgent AS a
			ON rt.wAgentCodeIn = a.wAgentCodeIn
		LEFT OUTER JOIN cteSumAllCapitalAmountLst ct
			ON rt.wAgentCodeIn = ct.wAgentCodeIn
		LEFT OUTER JOIN RollsMary.dbo.mUsr AS u WITH (NOLOCK)
			ON u.RowID = cwt.wUpdBy
		LEFT OUTER JOIN RollsMary.dbo.mCompany AS c WITH (NOLOCK)
			ON c.wCompNo = cwt.wCompNo
		LEFT OUTER JOIN RollsMary.dbo.mCustomer AS mc
			ON cwt.wCustomerRid = mc.RowID
		LEFT OUTER JOIN RollsMary.dbo.mTable AS d WITH (NOLOCK)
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
		LEFT JOIN RollsMary.dbo.eCustWinLossDtl_Draft AS cwdr 
			ON cwdr.wCustWinLossTranRID = cwt.RowID
		LEFT JOIN cteCustWinLossRelate ccwlr
			ON ccwlr.RowID = cwt.RowID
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
		)
	SELECT *
	FROM cteData cd,
		cteCnt cc
	ORDER BY cd.RowID OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY

	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL BEGIN
		DROP TABLE #tmpCurrRate;
	END	
	IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL BEGIN
		DROP TABLE #sAllRollTran;
	END
	IF OBJECT_ID('tempdb..#sAllCustWinLossTran') IS NOT NULL BEGIN
		DROP TABLE #sAllCustWinLossTran;
	END
	IF OBJECT_ID('tempdb..#sAllCustWinLossDtl') IS NOT NULL BEGIN
		DROP TABLE #sAllCustWinLossDtl;
	END	

END


GO
