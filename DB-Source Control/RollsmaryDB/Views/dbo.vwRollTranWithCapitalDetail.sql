SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [dbo].[vwRollTranWithCapitalDetail]
AS
SELECT        rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn, 
                         rt.wCurrCode, rt.wCardCode, rt.wRolling, rt.wCustWinLoss, rt.wStatus, rt.wStatus_Place, rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt, rt.wTelbSessionID,
                         SUM(CASE WHEN rtdr.wRollTypeCode = 'C' THEN rtdr.wRollInput ELSE 0 END) AS wCapitalCash, 
                         SUM(CASE WHEN rtdr.wRollTypeCode = 'S' THEN rtdr.wRollInput ELSE 0 END) AS wCapitalShare, 
                         SUM(CASE WHEN rtdr.wRollTypeCode = 'I' THEN rtdr.wRollInput ELSE 0 END) AS wCapitalIOU, 
                         SUM(CASE WHEN rtdr.wRollTypeCode = 'CI' THEN rtdr.wRollInput ELSE 0 END) AS wCapitalCIOU
FROM            dbo.eRollTran AS rt LEFT OUTER JOIN
                         dbo.eRollTranDtl AS rtd ON rt.wTranNo = rtd.wTranNo LEFT OUTER JOIN
                         dbo.eRollTranDtlRatio AS rtdr ON rtd.RowID = rtdr.wReferRID
WHERE        (rtd.wSetType = 'KEY' OR
                         rtd.wSetType IS NULL)   OR
                         (rt.wRollCount = 0) 
GROUP BY rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn, 
                         rt.wCurrCode, rt.wCardCode, rt.wRolling, rt.wCustWinLoss, rt.wStatus, rt.wStatus_Place, rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt,rt.wTelbSessionID



GO
