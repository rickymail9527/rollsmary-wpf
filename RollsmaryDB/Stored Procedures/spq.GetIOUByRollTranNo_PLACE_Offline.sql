SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetIOUByRollTranNo_PLACE_Offline] (@pRollTranNo VARCHAR(30))
	WITH RECOMPILE
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteAllRollTranDtl AS
	(
		SELECT RowID, wTranNo, wIOURefNo FROM RollsMary_Offline.arch.vwRollTranDtl WITH (NOLOCK)
		UNION ALL
		SELECT RowID, wTranNo, wIOURefNo FROM RollsMary_Offline.dbo.eRollTranDtl WITH (NOLOCK)
		UNION ALL
		SELECT RowID, wTranNo, wIOURefNo FROM RollsMary.arch.vwRollTranDtl WITH (NOLOCK)
		UNION ALL
		SELECT RowID, wTranNo, wIOURefNo FROM RollsMary.dbo.eRollTranDtl WITH (NOLOCK)
	), cteAllIOUTran AS (
	     SELECT
		    wRefNo, wDate, wShift, wCurDateTime, wCurrCode, wAmount, wTotSetAmt, wUpdBy, wTranType
	     FROM RollsMary.dbo.eIOUTran AS eit
	     UNION ALL
	     SELECT
		    wRefNo, wDate, wShift, wCurDateTime, wCurrCode, wAmount, wTotSetAmt, wUpdBy, wTranType
	     FROM RollsMary.arch.vwIOUTran AS vit
	), cteIOURefNoLst
	AS (
		SELECT ertd.wIOURefNo
		FROM cteAllRollTranDtl ertd WITH (NOLOCK)
		WHERE ertd.wTranNo = @pRollTranNo
		GROUP BY ertd.wIOURefNo
		)
	SELECT ROW_NUMBER() OVER (
			ORDER BY ei.wRefNo
			) AS wSeqRID,
		ei.wRefNo,
		ei.wDate,
		ei.wShift,
		ei.wCurDateTime,
		ei.wCurrCode,
		ei.wAmount,
		ei.wTotSetAmt,
		ISNULL(ei.wAmount, 0) - ISNULL(ei.wTotSetAmt, 0) AS wOutstandingAmt,
		ei.wUpdBy
	FROM cteAllIOUTran ei
	INNER JOIN cteIOURefNoLst cinl
		ON ei.wRefNo = cinl.wIOURefNo
	WHERE ei.wTranType LIKE '%O'
END


GO
