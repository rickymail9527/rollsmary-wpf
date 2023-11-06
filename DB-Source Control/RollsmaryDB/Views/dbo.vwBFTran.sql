SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*Left Join mSettlePeriod sp on sp.wPeriodCodeIn = b.wPeriodCodeIn
Left Join mSettlePeriod sp1 on sp1.wPeriodCodeIn = b.wPeriodCodeIn_Process*/
CREATE VIEW [dbo].[vwBFTran]
AS
SELECT   b.RowID, c.wLocation AS wCompLocation, c.wLocationGrp AS wCompLocationGrp, b.wCompNo, b.wCageCodeIn, 
                b.wPeriodCodeIn, b.wPeriodCodeIn_Process, b.wDate, b.wShift, b.wCurDateTime, b.wTranNo, b.wAgentCodeIn, 
                b.wFrAgentCodeIn, b.wCurrCode, b.wInAmt, b.wOutAmt, b.wExpirePeriod, b.wActionType, b.wItemGrp, b.wRemark, 
                b.wTotSetAmt, b.wLastSettleDate, b.wSettleTranNo, b.wStatus, b.wUpdBy, b.wUpdDt, 
                b.wInAmt - b.wTotSetAmt AS wOutstandAmt, b.wFxRate, b.wInAmtHKD, b.wOutAmtHKD, b.wTotSetAmtHKD, 
                b.wInAmtHKD - b.wTotSetAmtHKD AS wOutstandAmtHKD, c.wCName AS wCompCName, c.wEName AS wCompEName, 
                c.wSortSeq AS wCompSeq, p.wCName AS wUpdCName, p.wName AS wUpdEName, a.wAgentCode, 
                a.wCName AS wAgentCName, a.wEName AS wAgentEName, a.wAgentCode_Display, a.wLineGrp, a.wViewGrp, 
                a1.wAgentCode AS wFrAgentCode, a1.wCName AS wFrAgentCName, a1.wEName AS wFrAgentEName, 
                a1.wLineGrp AS wFrLineGrp, SUBSTRING(b.wPeriodCodeIn, 4, 6) AS wYearMth, SUBSTRING(b.wPeriodCodeIn_Process, 
                4, 6) AS wYearMth_Process, 0 AS wUpdExpItem, b.wBFRID, b1.wInAmt AS wBF_Amt, 
                b1.wInAmt - b1.wTotSetAmt AS wBF_OutstandAmt, (CASE WHEN b.wBFRID IS NULL THEN NULL ELSE '*' END) 
                AS wBF_IndivdualSet, mcg.wCName AS wCageCName
FROM      dbo.eBFTran AS b LEFT OUTER JOIN
                dbo.eBFTran AS b1 ON b1.RowID = b.wBFRID LEFT OUTER JOIN
                dbo.eBFTranSettle AS s ON b.wActionType <> '' AND s.wSettleRID = b.RowID LEFT OUTER JOIN
                dbo.mCompany AS c ON c.wCompNo = b.wCompNo LEFT OUTER JOIN
                dbo.mUsr AS p ON p.RowID = b.wUpdBy LEFT OUTER JOIN
                dbo.mAgent AS a ON a.wAgentCodeIn = b.wAgentCodeIn AND UPPER(a.wType) = 'AGENT' LEFT OUTER JOIN
                dbo.mAgent AS a1 ON a1.wAgentCodeIn = b.wFrAgentCodeIn AND UPPER(a1.wType) = 'AGENT' LEFT OUTER JOIN
                dbo.mCage AS mcg ON mcg.wCageCodeIn = b.wCageCodeIn
GO
