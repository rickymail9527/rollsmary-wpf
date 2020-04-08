SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [eli].[vwWinLossTranWithPeriod]
AS
SELECT     c.RowID, c.wCompNo, c.wCompName, c.wTableName, c.wDate, c.wCustName, c.wCapitalRemark, c.wLeaveRemark, c.wLikeRemark, c.wStartTime, c.wCheckInTime, 
                      c.wCheckOutTime, c.wEndTime, c.wAgentCode, c.wAgentCodeIn, c.wName, c.wWinLoss, c.wStatus, c.wRemark, c.wGamePlayed, c.wLineGrp, c.wAgentName, 
                      c.wAgentEName, c.wRollingAmt, c.wCapitalAmt, c.wEliteCodeIn, c.wCustomerRid, s.wYear, s.wMonth, s.wStartDate, s.wEndDate
FROM         eli.vwCustWinLossTran AS c INNER JOIN
                      dbo.mSettlePeriod AS s ON c.wCompNo = s.wCompNo AND c.wDate BETWEEN s.wStartDate AND s.wEndDate








GO
