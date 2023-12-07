SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustWinLossForLog] (
/*
	版面：
	Remark: 獲取與日誌[dbo].[eCustWinLossTranLog]對應的column
	EXEC [spq].[GetCustWinLossForLog]  10000000021332
*/

	@pRowID BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;

		;WITH cteAllRollTran AS
		(
			SELECT wAgentCodeIn, wTranNo, wRolling, wChipCode, wCardCode, wCurrCode, wRefNoOperate, wRefNoBPlay, wIsOperateTran, wAgentStaffName FROM arch.vwRollTran WITH (NOLOCK)
			UNION ALL
			SELECT wAgentCodeIn, wTranNo, wRolling, wChipCode, wCardCode, wCurrCode, wRefNoOperate, wRefNoBPlay, wIsOperateTran, wAgentStaffName FROM dbo.eRollTran WITH (NOLOCK)
		),
		cteAllBPlayTran AS
		(
			SELECT RowID, wRefNo FROM dbo.eBPlayTran AS ebpt WITH (NOLOCK)
			UNION ALL
			SELECT RowID, wRefNo FROM arch.vwBPlayTran AS vbpt WITH (NOLOCK)
		),
		cteAllBPlayTranAgent AS
		(
			SELECT wAgentCodeIn, wBPlayTranRID, wRatio FROM dbo.eBPlayTranAgent AS ebpta WITH (NOLOCK)
			UNION ALL
			SELECT wAgentCodeIn, wBPlayTranRID, wRatio FROM arch.vwBPlayTranAgent AS vbpta WITH (NOLOCK)
		)
		SELECT DISTINCT cwt.RowID,
			--mc.RowID AS wCustomerRid,
			cwt.wCapitalRemark,
			cwt.wLeaveRemark,
			cwt.wCustRemark,
			cwt.wLikeRemark,
			cwt.wTableCodeIn,
			cwt.wOperateType,
			cwt.wPlayType,
			cwt.wStatus,
			a.wNickName AS wAgentNickName,
			cwt.wCustomerRid,
			rt.wAgentStaffName,
			cwld.wSeatID,
			cwt.wSeatType,
			cwt.wOccupiedTable,
			cwdr.wRemark AS wIpadRemark,
			cwdr.wWinLoss AS wIpadWinLoss,
			cwdr.wStatus AS wIpadStatus,
			cwdr.wEndTime AS wIpadEndTime,
			cwdr.wCapitalRemark_IPad AS wIpadCapitalRemark,
			cwdr.wLeaveRemark_IPad AS wIpadLeaveRemark,
			cwts.wFollowBy AS wTableFollowBy,
			cwt.wUpdBy,
			cwt.wUpdDt,
			ebpta.wRatio AS wPlayRatio,
			0.0000 AS wTopAmt,
			cwt.wRemark,
			cwt.wRealStartTime AS wStartTime,
			cwt.wRealEndTime AS wEndTime,
			cwt.wCurrCode,
			cwt.wWinLoss,
			cwt.wRollingAmt,
			rt.wRefNoBPlay,
			cwt.wCustName
		FROM dbo.eCustWinLossTran AS cwt
		LEFT JOIN dbo.eCustWinLossDtl cwld
			ON cwld.wCustWinLossTranRID = cwt.RowID
		LEFT OUTER JOIN cteAllRollTran AS rt WITH (NOLOCK)
			ON cwt.wRollTranNo = rt.wTranNo
	     LEFT JOIN cteAllBPlayTran AS ebpt 
			ON ebpt.wRefNo = rt.wRefNoBPlay
		LEFT JOIN cteAllBPlayTranAgent AS ebpta 
			ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = rt.wAgentCodeIn
		LEFT OUTER JOIN dbo.mAgent AS a
			ON rt.wAgentCodeIn = a.wAgentCodeIn
		LEFT OUTER JOIN dbo.mCustomer AS mc
			ON cwt.wCustomerRid = mc.RowID
		LEFT JOIN dbo.eCustWinLossDtl_Draft AS cwdr 
			ON cwdr.wCustWinLossTranRID = cwt.RowID
		LEFT JOIN dbo.eCustWinLossTableStaff AS cwts 
			ON cwt.wTableCodeIn  = CAST(cwts.wTableRID AS VARCHAR(14)) AND cwts.wStatus = 'O'
		WHERE cwt.RowID = @pRowID 
					

END










GO
