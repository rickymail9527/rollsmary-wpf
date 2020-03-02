SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwAgentLock]
AS
SELECT
    eal.RowID,
    eal.wCompNo,
    eal.wCageCodeIn,
    eal.wCurDateTime,
    eal.wAgentCodeIn,
    eal.wActionCode,
    eal.wToken,
    eal.wExt,
    eal.wFailCnt,
    eal.wStatus,
    eal.wReqLock,
    eal.wUpdBy,
    eal.wUpdDt,
    eal.wHasIVR,
    eal.wIVRInputPwd,
    eal.wIVRAgentCodeIn,
    eal.wMacAddr,
    eal.wExpireDateTime,
    eal.wAuthID,
    eal.wRemark,
    eal.wMachineName,
    eal.wFinalAuthID
FROM [RollsMary].[dbo].eAgentLock AS eal
WHERE 1 = 0;








GO
