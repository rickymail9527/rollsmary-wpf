SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwBFControl]
AS
SELECT
    ebc.RowID,
    ebc.wCompNo,
    ebc.wCageCodeIn,
    ebc.wCurDateTime,
    ebc.wAgentCodeIn,
    ebc.wDept,
    ebc.wUserLineGrp,
    ebc.wItemGrp,
    ebc.wPaymentMethod,
    ebc.wRemark,
    ebc.wHistory,
    ebc.wResponse,
    ebc.wStatus,
    ebc.wCrtBy,
    ebc.wUpdBy,
    ebc.wUpdDt,
    ebc.wStartDate,
    ebc.wEndDate,
    ebc.wManageBy,
    ebc.wStartBy,
    ebc.wEndBy,
    ebc.wAssignedCompNo,
    ebc.wNotifyDateTime
FROM [RollsMary].[dbo].eBFControl AS ebc
WHERE 1 = 0;








GO
