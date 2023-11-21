SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*WHERE a.RowID IN (SELECT MAX(RowID) FROM eCustWinLossTran GROUP BY wRollTranNo,wCustName)
WITH WLSum AS (SELECT        MAX(RowID) AS RowId
                                        FROM            dbo.eCustWinLossTran*/
CREATE VIEW [eli].[vwCustWinLossTran]
AS
SELECT        a.RowID, b.wCompNo, e.wCName + e.wEName AS wCompName, d.wTableCName + d.wTableEName AS wTableName, a.wDate, ISNULL(mc.wCustCName, '') 
                         AS wCustName, a.wCapitalRemark, a.wLeaveRemark, a.wLikeRemark, a.wStartTime, a.wRealStartTime AS wCheckInTime, a.wRealEndTime AS wCheckOutTime, 
                         ISNULL(a.wEndTime, GETDATE()) AS wEndTime, c.wAgentCode, b.wAgentCodeIn, c.wCName + c.wEName AS wName, a.wWinLoss, a.wStatus, a.wRemark, 
                         DATEDIFF(HOUR, ISNULL(a.wRealStartTime, a.wStartTime), ISNULL(a.wEndTime, GETDATE())) AS wGamePlayed, c.wLineGrp, c.wCName AS wAgentName, 
                         c.wEName AS wAgentEName, a.wRollingAmt, a.wCapitalAmt, mc.wEliteCodeIn, a.wCustomerRid
FROM            dbo.eCustWinLossTran AS a INNER JOIN
                         dbo.eRollTran AS b ON a.wRollTranNo = b.wTranNo AND ISNULL(b.wShowType, N'') IN ('', 'BX','E') LEFT OUTER JOIN
                         dbo.mAgent AS c ON b.wAgentCodeIn = c.wAgentCodeIn LEFT OUTER JOIN
                         dbo.mTable AS d ON a.wTableCodeIn = d.wTableCodeIn LEFT OUTER JOIN
                         dbo.mCompany AS e ON b.wCompNo = e.wCompNo LEFT OUTER JOIN
                         dbo.mCustomer AS mc ON a.wCustomerRid = mc.RowID




GO
