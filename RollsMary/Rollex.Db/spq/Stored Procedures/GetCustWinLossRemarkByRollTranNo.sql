
CREATE PROCEDURE [spq].[GetCustWinLossRemarkByRollTranNo] (
	@pRollTranNo AS VARCHAR(14)
	/*
		exec [spq].[GetCustWinLossRemarkByRollTranNo] 10000000010485
	*/
)
AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteCustWinLossTranJoin
	AS (
		SELECT ecwlt.RowID,
			(CASE WHEN ISNULL(ecwlt.wRelateCustWLTranRID, 0) = 0 THEN ecwlt.RowID ELSE wRelateCustWLTranRID END) AS wRelateCustWLTranRID,
			ecwlt.wDate
		FROM dbo.eCustWinLossTran ecwlt
		WHERE ecwlt.wRollTranNo = @pRollTranNo
		),
	cteCustWinLossTranMax
	AS (
		SELECT Max(cte.wDate) AS wMaxDate,
			cte.wRelateCustWLTranRID
		FROM cteCustWinLossTranJoin cte
		GROUP BY cte.wRelateCustWLTranRID
		),
	cteCustWinLossTran
	AS (
		SELECT ecwlt.RowID AS wCustWinLossRID
		FROM dbo.eCustWinLossTran ecwlt
		INNER JOIN cteCustWinLossTranMax tcwlt
			ON ecwlt.wDate = tcwlt.wMaxDate
				AND (
					tcwlt.wRelateCustWLTranRID = ecwlt.wRelateCustWLTranRID
					OR tcwlt.wRelateCustWLTranRID = ecwlt.RowID
					)
		WHERE ecwlt.wRollTranNo = @pRollTranNo
		)
	SELECT ecwlr.wRemarkType,
		ecwlr.wAmtType,
		SUM(ecwlr.wAmt) AS wAmt,
		ecwlr.wIsAddCapital,
		ecwlr.wAction
	FROM cteCustWinLossTran cwl
	LEFT JOIN eCustWinLossRemark ecwlr
		ON cwl.wCustWinLossRID = ecwlr.wCustWinLossTranRID
	WHERE ecwlr.wRemarkType = 'LEAVE'
	GROUP BY ecwlr.wSeqNo,
		ecwlr.wRemarkType,
		ecwlr.wAmtType,
		wIsAddCapital,
		ecwlr.wAction
	ORDER BY ecwlr.wSeqNo,
		ecwlr.wRemarkType,
		ecwlr.wAmtType,
		wIsAddCapital,
		ecwlr.wAction

END