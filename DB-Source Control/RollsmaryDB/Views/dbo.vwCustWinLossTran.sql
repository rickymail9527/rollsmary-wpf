SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*WHERE a.RowID IN (SELECT MAX(RowID) FROM eCustWinLossTran GROUP BY wRollTranNo,wCustName)*/
CREATE VIEW [dbo].[vwCustWinLossTran]
AS
WITH WLSum AS (SELECT        MAX(RowID) AS RowId
                                        FROM            dbo.eCustWinLossTran
                                        GROUP BY wRollTranNo, wCustName)
    SELECT        a.RowID, b.wCompNo AS rCompNo, e.wCName + e.wEName AS rCompName, f.wCName + f.wEName AS rCageName, 
                              d.wTableCName + d.wTableEName AS rTableName, a.wDate AS rDate, ISNULL(mc.wCustCName, '') AS rCustName, a.wCapitalRemark AS rCapitalRemark, 
                              a.wLeaveRemark AS rLeaveRemark, a.wLikeRemark AS rLikeRemark, a.wStartTime AS rStartTime, a.wRealStartTime AS rRealStartTime, 
                              a.wRealEndTime AS rRealEndTime, ISNULL(a.wEndTime, GETDATE()) AS rEndTime, a.wPlayType, c.wAgentCode AS rAgentCode, b.wAgentCodeIn AS rAgentCodeIn, 
                              c.wCName + c.wEName AS rName, a.wWinLoss AS rWinLoss, a.wStatus AS rStatus, a.wRemark AS rRemark, DATEDIFF(HOUR, ISNULL(a.wRealStartTime, 
                              a.wStartTime), ISNULL(a.wEndTime, GETDATE())) AS rGamePlayed, c.wLineGrp AS rLineGrp, mc.wEliteCodeIn
     FROM            dbo.eCustWinLossTran AS a INNER JOIN
                              WLSum AS ws ON a.RowID = ws.RowId LEFT OUTER JOIN
                              dbo.eRollTran AS b ON a.wRollTranNo = b.wTranNo AND ISNULL(b.wShowType, N'') IN ('', 'BX','E') LEFT OUTER JOIN
                              dbo.mAgent AS c ON b.wAgentCodeIn = c.wAgentCodeIn LEFT OUTER JOIN
                              dbo.mTable AS d ON a.wTableCodeIn = d.wTableCodeIn LEFT OUTER JOIN
                              dbo.mCompany AS e ON b.wCompNo = e.wCompNo LEFT OUTER JOIN
                              dbo.mCage AS f ON b.wCageCodeIn = f.wCageCodeIn LEFT OUTER JOIN
                              dbo.mCustomer AS mc ON a.wCustomerRid = mc.RowID




GO
