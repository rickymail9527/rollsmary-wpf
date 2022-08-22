SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustWinLoss_SMS] (
	@pLineGrp NVARCHAR(10),
	@pRowID BIGINT,
	@pCurrCode VARCHAR(3),
	@pPageSize INT = 20,
	@pPageNum INT = 1
	)
AS
BEGIN
	SET NOCOUNT ON;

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
	cteAllCustWinLossTran 
	AS (
		SELECT RowID, wCompNo, wCageCodeIn, wRollTranNo, wDate, wCapitalAmt, wCapitalRemark, wLeaveRemark, wLikeRemark,
		wCustRemark, wStartTime, wEndTime, wWinLoss, wFxRate, wTableCodeIn, wRealEndTime, wRealStartTime, wCurrCode,
		wOperateType, wPlayType, wStatus, wUpdBy, wUpdDt, wAgentType, wCustomerRid, wRollingAmt, wBatchNo, wRouteSessionID,
		wRouteUsrID, wRemark FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wRollTranNo, wDate, wCapitalAmt, wCapitalRemark, wLeaveRemark, wLikeRemark,
		wCustRemark, wStartTime, wEndTime, wWinLoss, wFxRate, wTableCodeIn, wRealEndTime, wRealStartTime, wCurrCode,
		wOperateType, wPlayType, wStatus, wUpdBy, wUpdDt, wAgentType, wCustomerRid, wRollingAmt, wBatchNo, wRouteSessionID,
		wRouteUsrID, wRemark FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock)
		),
	cteWinLossTran
	AS (
		SELECT *
		FROM cteAllCustWinLossTran ecwlt
		WHERE ecwlt.wCurrCode = @pCurrCode
			OR @pCurrCode = ''
		),
	cteAllRollTran AS
	(
		Select wAgentCodeIn, wTranNo, wRolling, wChipCode, wCardCode, wCurrCode, wRefNoOperate, wRefNoBPlay, wIsOperateTran, wAgentStaffName from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select wAgentCodeIn, wTranNo, wRolling, wChipCode, wCardCode, wCurrCode, wRefNoOperate, wRefNoBPlay, wIsOperateTran, wAgentStaffName from dbo.eRollTran WITH (nolock)
	),
	cteAllBPlayTranDtl AS
	(
		  SELECT RowID, wSeqNo FROM dbo.eBPlayTranDtl AS ebptd
		  UNION ALL
		  SELECT RowID, wSeqNo FROM arch.vwBPlayTranDtl AS vbptd
	),
	cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wCapitalAmt, wStatus FROM dbo.eCreditTran AS ect WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wCapitalAmt, wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
	),
	cteAllCustWinLossDtl AS (
		SELECT RowID, wSeatID, wCustWinLossTranRID FROM dbo.eCustWinLossDtl AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wSeatID, wCustWinLossTranRID FROM arch.vwCustWinLossDtl AS vct WITH (nolock)
	),
	cteAllOperateTranDtl AS (
			 SELECT eotd.RowID, eotd.wStatusOperate, eotd.wStatusPlace, eotd.wAmount, eotd.wRolling, eotd.wWinLoss, eotd.wRollTranNo FROM dbo.eOperateTranDtl AS eotd
			--  UNION ALL
			--  SELECT votd.RowID, votd.wStatusOperate, votd.wStatusPlace, votd.wAmount, votd.wRolling, votd.wWinLoss, votd.wRollTranNo FROM arch.vwOperateTranDtl AS votd
	),
	cteAllRollTranDtlBPlay AS (
		SELECT ertdbp.wTranNo, ertdbp.wBPlayTranDtlRID FROM dbo.eRollTranDtlBPlay AS ertdbp
		UNION ALL
		SELECT vrtdbp.wTranNo, vrtdbp.wBPlayTranDtlRID FROM arch.vwRollTranDtlBPlay AS vrtdbp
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
			c.wCName AS wCompCName,
			cwt.wRollingAmt,
			cwt.wBatchNo,
			a.wAgentCode_Display,
			d.wTableCName AS wTableName,
			d.wRoomCName,
			mc.wEliteCodeIn,
			rt.wIsOperateTran,
			otd.RowID AS wOperateTranDtlRID,
			otd.wStatusOperate AS wOpStatusOperate,
			otd.wStatusPlace AS wOpStatusPlace,
			otd.wAmount AS wOpAmount,
			otd.wRolling AS wOpRolling,
			otd.wWinLoss AS wOpWinLoss,
			cwt.wRouteUsrID,
			cwt.wRouteSessionID,
			rt.wRefNoBPlay,
			bpd.wSeqNo AS wBPlaySeqNo,
			cwt.wAgentType,
			rt.wChipCode,
			wSeatID
		FROM cteWinLossTran AS cwt
		LEFT JOIN cteAllCustWinLossDtl cwld
			ON cwld.wCustWinLossTranRID = cwt.RowID
		LEFT OUTER JOIN cteAllRollTran AS rt WITH (NOLOCK) 
			ON cwt.wRollTranNo = rt.wTranNo
		LEFT OUTER JOIN dbo.mAgent AS a
			ON rt.wAgentCodeIn = a.wAgentCodeIn
		LEFT OUTER JOIN cteAllCreditTran AS ct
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
		LEFT OUTER JOIN cteAllOperateTranDtl AS otd
			ON otd.wRollTranNo = rt.wTranNo
		LEFT OUTER JOIN cteAllRollTranDtlBPlay AS rbp
			ON rbp.wTranNo = rt.wTranNo
		LEFT OUTER JOIN cteAllBPlayTranDtl AS bpd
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

GO
