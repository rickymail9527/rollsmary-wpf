
CREATE PROCEDURE [spq].[GetIOUByRollTranNo_PLACE] (@pRollTranNo VARCHAR(30))
	WITH RECOMPILE
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteIOURefNoLst
	AS (
		SELECT ertd.wIOURefNo
		FROM dbo.eRollTranDtl ertd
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
	FROM dbo.eIOUTran ei
	INNER JOIN cteIOURefNoLst cinl
		ON ei.wRefNo = cinl.wIOURefNo
	WHERE ei.wTranType LIKE '%O'
END