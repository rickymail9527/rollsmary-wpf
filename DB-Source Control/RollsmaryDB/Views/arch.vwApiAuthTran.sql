SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwApiAuthTran]
AS
SELECT
    eaat.RowID,
    eaat.wType,
    eaat.wProcessType,
    eaat.wAgentCodeIn,
    eaat.wAgentCodeIn_Auth,
    eaat.wCurDateTime,
    eaat.wReferGuid,
    eaat.wGuid,
    eaat.wOneTimePassword,
    eaat.wStatus,
    eaat.wFailCnt,
    eaat.wIVRFailCnt,
    eaat.wSysFailCnt,
    eaat.wResetOTPCnt
FROM [RollsMary].[dbo].eApiAuthTran AS eaat
WHERE 1 = 0;








GO
