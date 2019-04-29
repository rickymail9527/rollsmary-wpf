CREATE PROCEDURE [spq].[GetSMSCustWinLossRemark]
(
    @pCustWinLossTranRID AS			BIGINT = 0
)
AS
BEGIN
	SET NOCOUNT ON;
    SELECT ecwlr.wRemarkType , ecwlr.wAmtType, SUM(ecwlr.wAmt) AS wAmt, ecwlr.wIsAddCapital, ecwlr.wAction FROM dbo.eCustWinLossRemark ecwlr
	WHERE ecwlr.wCustWinLossTranRID = @pCustWinLossTranRID
	GROUP BY ecwlr.wSeqNo, ecwlr.wRemarkType, ecwlr.wAmtType, wIsAddCapital, ecwlr.wAction
	ORDER BY ecwlr.wSeqNo, ecwlr.wRemarkType, ecwlr.wAmtType, wIsAddCapital, ecwlr.wAction
END