SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO





CREATE VIEW [dbo].[vwCounterRollInfo]
AS
SELECT        MAX(b.RowID) AS RowID, b.wCompNo AS rCompNo, b.wCageCodeIn AS rCageCodeIn, b.wDate AS rDate, b.wShift AS rShift, a.wCounter AS rCounter, 
                         c.wAgentCodeIn AS rAgentCodeIn, c.wAgentCode AS rAgentCode,  MAX(c.wAgentCode_Display) AS rAgentCode_Display, MAX(c.wCName) AS rCName, MAX(c.wEName) AS rEName, SUM(b.wRolling) AS rSumRollTot, 
                         MAX(b.wRollDateTime) AS rLastRollTime,c.wSort1 as rSort1,c.wSort2 as rSort2,c.wSort3 as rSort3,
                             (SELECT        wRolling
                               FROM            dbo.eRollTranDtl
                               WHERE        (RowID = MAX(b.RowID))) AS rLastRollAmt,
                             (SELECT        wMthBal
                               FROM            dbo.eRollTranDtl AS eRollTranDtl_1
                               WHERE        (RowID = MAX(b.RowID))) AS rMthBal, c.wLineGrp AS rLineGrp, a.wCardCode AS rCardCode
FROM            dbo.eRollTran AS a LEFT OUTER JOIN
                         dbo.eRollTranDtl AS b ON a.wTranNo = b.wTranNo AND a.wCompNo = b.wCompNo LEFT OUTER JOIN
                         dbo.mAgent AS c ON c.wAgentCodeIn = a.wAgentCodeIn
GROUP BY b.wCompNo, b.wCageCodeIn, b.wDate, b.wShift, a.wCounter, c.wAgentCodeIn, c.wAgentCode, c.wAgentCode_Display, c.wLineGrp, a.wCardCode,c.wSort1,c.wSort2,c.wSort3









GO
