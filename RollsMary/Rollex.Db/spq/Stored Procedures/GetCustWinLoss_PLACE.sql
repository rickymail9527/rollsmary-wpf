CREATE PROCEDURE [spq].[GetCustWinLoss_PLACE] (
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
		DECLARE @sOpNewDbFlow  VARCHAR(1);
	SET @sOpNewDbFlow =  [dbo].[fnGetIsOpNewDbFlow]();
	/*
	  --取得營運是否用New Db Flow，用於Check RollsMary用到的Operate table是否用New Db
	   --Y 取得Operate table的值返回NULL，讓ViewModel層根據相關的Key從RollsMary_Operate db取得.
	  --N 直接Join Operate相關的table
	*/


	WITH cteAgentBal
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
		SELECT *
		FROM dbo.eCustWinLossTran ecwlt
		WHERE ecwlt.wCurrCode = @pCurrCode
			OR @pCurrCode = ''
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
			rt.wChipCode,
			wSeatID,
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
			cwt.wShowSMSRemark
		FROM cteWinLossTran AS cwt
		LEFT JOIN dbo.eCustWinLossDtl cwld
			ON cwld.wCustWinLossTranRID = cwt.RowID
		LEFT OUTER JOIN dbo.eRollTran AS rt
			ON cwt.wRollTranNo = rt.wTranNo
		LEFT OUTER JOIN dbo.mAgent AS a
			ON rt.wAgentCodeIn = a.wAgentCodeIn
		LEFT OUTER JOIN dbo.eCreditTran AS ct
			ON rt.wAgentCodeIn = ct.wAgentCodeIn
				AND ct.wStatus = 'O'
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
		SELECT count(cd.RowID) AS wCnt
		FROM cteData cd
		)
	SELECT *
	FROM cteData cd,
		cteCnt cc
	ORDER BY cd.RowID OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
END