SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [arch].[vwCustWinLossRemark]
AS
SELECT   RowID, wCustWinLossTranRID, wRemarkType, wAction, wAmt, wAmtType, wSeqNo, wUpdDt, wDate, wIsAddCapital, 
                wInputType
FROM      dbo.eCustWinLossRemark AS ecwlr
WHERE   (1 = 0)
GO
