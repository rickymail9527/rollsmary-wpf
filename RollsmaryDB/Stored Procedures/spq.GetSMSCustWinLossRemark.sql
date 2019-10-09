SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSCustWinLossRemark]
(
    @pCustWinLossTranRID AS   BIGINT = 0
)
AS
BEGIN
	 SET NOCOUNT ON;

	 if exists(select * from sys.servers where name = N'RMDB-RLM-DB01' and [catalog] = 'Rollsmary') BEGIN
		exec [RMDB-RLM-DB01].[Rollsmary].[spq].[GetSMSCustWinLossRemark] @pCustWinLossTranRID
		Return;
	END
	
	;WITH cteAllCustWinLossRemark AS (
		  SELECT RowID, wRemarkType, wAmt, wAmtType, wIsAddCapital, wAction, wCustWinLossTranRID, wSeqNo, wInputType FROM dbo.eCustWinLossRemark AS ect WITH (nolock)
		  UNION ALL
		  SELECT RowID, wRemarkType, wAmt, wAmtType, wIsAddCapital, wAction, wCustWinLossTranRID, wSeqNo, wInputType FROM arch.vwCustWinLossRemark AS vct WITH (nolock)
	 )
	
	 SELECT ecwlr.wRemarkType , ecwlr.wAmtType, SUM(ecwlr.wAmt) AS wAmt, ecwlr.wIsAddCapital, ecwlr.wAction ,ecwlr.wInputType
		FROM cteAllCustWinLossRemark ecwlr
	 WHERE ecwlr.wCustWinLossTranRID = @pCustWinLossTranRID AND ecwlr.wInputType = ''
	 GROUP BY ecwlr.wSeqNo, ecwlr.wRemarkType, ecwlr.wAmtType, wIsAddCapital, ecwlr.wAction,ecwlr.wInputType
	 ORDER BY ecwlr.wSeqNo, ecwlr.wRemarkType, ecwlr.wAmtType, wIsAddCapital, ecwlr.wAction,ecwlr.wInputType
END

GO
