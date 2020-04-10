SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [arch].[vwCustWinLossTranLog]
AS
SELECT
    ecwltl.RowID,
    ecwltl.wCustWinLossTranRID,
    ecwltl.wStep,
    ecwltl.wOperationType,
    ecwltl.wCustomerRid,
    ecwltl.wAgentStaffName,
    ecwltl.wTableCodeIn,
    ecwltl.wSeatType,
    ecwltl.wSeatID,
    ecwltl.wOccupiedTable,
    ecwltl.wCapitalRemark,
    ecwltl.wLeaveRemark,
    ecwltl.wCustRemark,
    ecwltl.wLikeRemark,
    ecwltl.wOperateType,
    ecwltl.wPlayType,
    ecwltl.wFollowBy,
    ecwltl.wPendingFollowBy,
    ecwltl.wTableFollowBy,
    ecwltl.wUpdBy,
    ecwltl.wUpdDt,
    ecwltl.wAgentNickName,
	ecwltl.wWinLoss_IPad,
	ecwltl.wStatus_IPad,
	ecwltl.wEndTime_IPad,
	ecwltl.wRemark_IPad,
	ecwltl.wCapitalRemark_IPad,
	ecwltl.wLeaveRemark_IPad
FROM [RollsMary].[dbo].eCustWinLossTranLog AS ecwltl
WHERE 1 = 0;









GO
