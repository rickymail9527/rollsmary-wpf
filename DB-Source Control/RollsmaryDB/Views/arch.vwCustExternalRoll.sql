SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwCustExternalRoll]
AS
SELECT
    ecer.RowID,
    ecer.wCompNo,
    ecer.wDate,
    ecer.wShift,
    ecer.wCurDateTime,
    ecer.wAgentCodeIn,
    ecer.wCustomerRid,
    ecer.wRollTranRid,
    ecer.wCurrCode,
    ecer.wTotRollingAmt,
    ecer.wTotWinLoss,
    ecer.wStatus,
    ecer.wSysStage,
    ecer.wUpdBy,
    ecer.wUpdDt
FROM [RollsMary].[dbo].eCustExternalRoll AS ecer
WHERE 1 = 0;








GO
