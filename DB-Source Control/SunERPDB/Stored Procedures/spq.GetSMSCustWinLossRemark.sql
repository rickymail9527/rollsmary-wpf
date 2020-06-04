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

	 IF EXISTS(SELECT * FROM sys.servers WHERE name = N'RMDB-RLM-DB01' AND [catalog] = 'Rollsmary') BEGIN
		EXEC [RMDB-RLM-DB01].[Rollsmary].[spq].[GetSMSCustWinLossRemark] @pCustWinLossTranRID
		RETURN;
	END
	
	;WITH cteAllCustWinLossRemark AS (
		  SELECT RowID, wRemarkType, wAmt, wAmtType, wIsAddCapital, wAction, wCustWinLossTranRID, wSeqNo, wInputType FROM RollsMary.dbo.eCustWinLossRemark AS ect WITH (NOLOCK)
		  UNION ALL
		  SELECT RowID, wRemarkType, wAmt, wAmtType, wIsAddCapital, wAction, wCustWinLossTranRID, wSeqNo, wInputType FROM RollsMary.arch.vwCustWinLossRemark AS vct WITH (NOLOCK)
	 )
	
	 SELECT ecwlr.wRemarkType , ecwlr.wAmtType, SUM(ecwlr.wAmt) AS wAmt, ecwlr.wIsAddCapital, ecwlr.wAction ,ecwlr.wInputType
		FROM cteAllCustWinLossRemark ecwlr
	 WHERE ecwlr.wCustWinLossTranRID = @pCustWinLossTranRID AND ecwlr.wInputType = ''
	 GROUP BY ecwlr.wSeqNo, ecwlr.wRemarkType, ecwlr.wAmtType, wIsAddCapital, ecwlr.wAction,ecwlr.wInputType
	 ORDER BY ecwlr.wSeqNo, ecwlr.wRemarkType, ecwlr.wAmtType, wIsAddCapital, ecwlr.wAction,ecwlr.wInputType
END

GO
