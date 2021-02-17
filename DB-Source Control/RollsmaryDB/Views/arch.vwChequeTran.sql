SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwChequeTran]
AS
SELECT
    ect.RowID,
    ect.wCompNo,
    ect.wCageCodeIn,
    ect.wDate,
    ect.wCurDateTime,
    ect.wShift,
    ect.wCounter,
    ect.wTranType,
    ect.wAgentCodeIn,
    ect.wBankCode,
    ect.wChqNo,
    ect.wChqCodeIn,
    ect.wChqDate,
    ect.wAmount,
    ect.wRemark,
    ect.wUpdBy,
    ect.wUpdDt
FROM [RollsMary].[dbo].eChequeTran AS ect
WHERE 1 = 0;








GO
