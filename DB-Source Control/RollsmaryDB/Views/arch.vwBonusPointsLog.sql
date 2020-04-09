SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwBonusPointsLog]
AS
SELECT
    ebpl.RowID,
    ebpl.wBatchNo,
    ebpl.wYearMth,
    ebpl.wCurDateTime,
    ebpl.wCompNo,
    ebpl.wLineGrp,
    ebpl.wAgentCodeIn,
    ebpl.wLineRolling,
    ebpl.wPoints,
    ebpl.wReceive,
    ebpl.wSubReceive,
    ebpl.wExpired,
    ebpl.wUpdBy,
    ebpl.wUpdDt,
    ebpl.wApproveBy,
    ebpl.wApproveDt,
    ebpl.wStatus,
    ebpl.wSMSStatus,
    ebpl.wIsVoid,
    ebpl.wRemark,
    ebpl.wRealReceive,
    ebpl.wRolling
FROM [RollsMary].[dbo].eBonusPointsLog AS ebpl
WHERE 1 = 0;








GO
