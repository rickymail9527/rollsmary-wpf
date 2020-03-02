SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwCreditControl]
AS
SELECT
    ecc.RowID,
    ecc.wCompNo,
    ecc.wCageCodeIn,
    ecc.wCurDateTime,
    ecc.wAgentCodeIn,
    ecc.wLocation,
    ecc.wTaskName,
    ecc.wTaskDesc,
    ecc.wUserLineGrp,
    ecc.wRemark,
    ecc.wResponse,
    ecc.wStatus,
    ecc.wCrtBy,
    ecc.wUpdBy,
    ecc.wUpdDt,
    ecc.wFollowDate,
    ecc.wDelayCount,
    ecc.wRemind,
    ecc.wPaymentMethod,
    ecc.wPaymentRemark,
    ecc.wIOUHistory,
    ecc.wHoldCommission,
    ecc.wType
FROM [RollsMary].[dbo].eCreditControl AS ecc
WHERE 1 = 0;








GO
