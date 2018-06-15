SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwCreditControlTmpCredit]
AS
SELECT
    ecctc.RowID,
    ecctc.wCompNo,
    ecctc.wCageCodeIn,
    ecctc.wCurDateTime,
    ecctc.wDate,
    ecctc.wShift,
    ecctc.wPeriodCodeIn,
    ecctc.wAgentCodeIn,
    ecctc.wNoticeDate,
    ecctc.wCreditTmpAmt,
    ecctc.wCreditLimitDate,
    ecctc.wCreditMarker,
    ecctc.wRemark,
    ecctc.wUpdBy,
    ecctc.wUpdDt
FROM [RollsMary].[dbo].eCreditControlTmpCredit AS ecctc
WHERE 1 = 0;








GO
