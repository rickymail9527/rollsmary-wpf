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
		SELECT vrtd.RowID, vrtd.wTranNo, ertdi.wIOURefNo FROM RollsMary_Offline.arch.vwRollTranDtl vrtd WITH (NOLOCK)
		LEFT JOIN dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=vrtd.RowID      
		UNION ALL
		SELECT ertd.RowID, ertd.wTranNo, ertdi.wIOURefNo FROM RollsMary_Offline.dbo.eRollTranDtl ertd WITH (NOLOCK)
				LEFT JOIN dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=ertd.RowID      
		UNION ALL
		SELECT ertd.RowID, ertd.wTranNo, ertdi.wIOURefNo FROM RollsMary.arch.vwRollTranDtl ertd WITH (NOLOCK)
				LEFT JOIN dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=ertd.RowID      
		UNION ALL
		SELECT ertd.RowID, ertd.wTranNo, ertdi.wIOURefNo FROM RollsMary.dbo.eRollTranDtl ertd WITH (NOLOCK)
		LEFT JOIN dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=ertd.RowID      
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
