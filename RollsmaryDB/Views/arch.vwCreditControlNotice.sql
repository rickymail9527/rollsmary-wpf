SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwCreditControlNotice]
AS
SELECT
    eccn.RowID,
    eccn.wCompNo,
    eccn.wCageCodeIn,
    eccn.wCurDateTime,
    eccn.wDate,
    eccn.wShift,
    eccn.wPeriodCodeIn,
    eccn.wAgentCodeIn,
    eccn.wTitle,
    eccn.wTelNo,
    eccn.wCreditAmt,
    eccn.wCreditDate,
    eccn.wIOUOutstanding,
    eccn.wIOUOutstandingExpire,
    eccn.wLastExpireDay,
    eccn.wPenalty,
    eccn.wResponse,
    eccn.wSolution,
    eccn.wCenterRemark,
    eccn.wCEORemark,
    eccn.wUpdBy,
    eccn.wUpdDt,
    eccn.wLastReturnDate,
    eccn.wLastReturnAmt,
    eccn.wNotice
FROM [RollsMary].[dbo].eCreditControlNotice AS eccn
WHERE 1 = 0;








GO
