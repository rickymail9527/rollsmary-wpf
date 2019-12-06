SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwChipIntTmp_Dtl]
AS
SELECT
    ecitd.RowID,
    ecitd.wPeriod,
    ecitd.wAgentCodeIn,
    ecitd.wDate,
    ecitd.wShift1_Open,
    ecitd.wShift1_Close,
    ecitd.wShift2_Open,
    ecitd.wShift2_Close,
    ecitd.wShift3_Open,
    ecitd.wShift3_Close,
    ecitd.wShift1_Interest,
    ecitd.wShift2_Interest,
    ecitd.wShift3_Interest,
    ecitd.wShift1_OverDueIOUAmt,
    ecitd.wShift2_OverDueIOUAmt,
    ecitd.wShift3_OverDueIOUAmt,
    ecitd.wShift1_IOUAmt,
    ecitd.wShift2_IOUAmt,
    ecitd.wShift3_IOUAmt,
    ecitd.wTotalInterest,
    ecitd.wTotalInterestOverDueDeduct,
    ecitd.wTotalRealInterest,
    ecitd.wLocationGrp,
    ecitd.wCurrCode,
    ecitd.wFxRate,
    ecitd.wUserLineGrp
FROM [RollsMary].[dbo].eChipIntTmp_Dtl AS ecitd
WHERE 1 = 0;








GO
