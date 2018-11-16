SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCustWinLossRemarkByRollTranNo] (
	@pRollTranNo AS VARCHAR(14)
	/*
		exec [spq].[GetCustWinLossRemarkByRollTranNo] 10000000010485
	*/
)
AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteAllCustWinLossTran 
	AS (
		SELECT RowID, wRelateCustWLTranRID, wDate, wRollTranNo FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
		UNION ALL
		SELECT RowID, wRelateCustWLTranRID, wDate, wRollTranNo FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock)
		), 
	cteCustWinLossTranJoin
	AS (
		SELECT ecwlt.RowID,
			(CASE WHEN ISNULL(ecwlt.wRelateCustWLTranRID, 0) = 0 THEN ecwlt.RowID ELSE wRelateCustWLTranRID END) AS wRelateCustWLTranRID,
			ecwlt.wDate
		FROM cteAllCustWinLossTran ecwlt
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
		FROM cteAllCustWinLossTran ecwlt
		INNER JOIN cteCustWinLossTranMax tcwlt
			ON ecwlt.wDate = tcwlt.wMaxDate
				AND (
					tcwlt.wRelateCustWLTranRID = ecwlt.wRelateCustWLTranRID
					OR tcwlt.wRelateCustWLTranRID = ecwlt.RowID
					)
		WHERE ecwlt.wRollTranNo = @pRollTranNo
		),
	cteAllCustWinLossRemark AS (
		SELECT RowID, wRemarkType, wAmtType, wAmt, wIsAddCapital, wAction, wCustWinLossTranRID, wInputType, wSeqNo 
		FROM dbo.eCustWinLossRemark AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wRemarkType, wAmtType, wAmt, wIsAddCapital, wAction, wCustWinLossTranRID, wInputType, wSeqNo  
		FROM arch.vwCustWinLossRemark AS vct WITH (nolock)
	)
	SELECT ecwlr.wRemarkType,
		ecwlr.wAmtType,
		SUM(ecwlr.wAmt) AS wAmt,
		ecwlr.wIsAddCapital,
		ecwlr.wAction
	FROM cteCustWinLossTran cwl
	LEFT JOIN cteAllCustWinLossRemark ecwlr
		ON cwl.wCustWinLossRID = ecwlr.wCustWinLossTranRID
	WHERE ecwlr.wRemarkType = 'LEAVE'
		AND ecwlr.wInputType = ''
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
GO
