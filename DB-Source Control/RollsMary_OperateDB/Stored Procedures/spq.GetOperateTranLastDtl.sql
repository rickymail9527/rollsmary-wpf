SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOperateTranLastDtl]
	@pHRID AS BIGINT = - 1
AS
BEGIN
	SET NOCOUNT ON;
	WITH cteOperateTranSeqNo AS (
		SELECT
    		wOperateTranRID,
			wLastSeqNo = MAX(wSeqNo)
		FROM
    		eOperateTranDtl
		WHERE
    		wStatusOperate != '9'
		GROUP BY
    		wOperateTranRID
    ),cteOperateTranDtl AS(
		SELECT	
			otd.RowID, otd.wOperateTranRID, ot.wRefNo, otd.wSeqNo, otd.wAgentCodeIn, seq.wLastSeqNo
		FROM 
			eOperateTran ot
		INNER JOIN
			eOperateTranDtl otd on ot.RowID = otd.wOperateTranRID
		LEFT JOIN
    		cteOperateTranSeqNo seq ON ot.RowID = seq.wOperateTranRID
		LEFT JOIN
    		eOPerateTranDtl otdLast ON ot.RowID = otdLast.wOperateTranRID AND otdLast.wSeqNo = seq.wLastSeqNo
	)

	SELECT TOP 1 *
	FROM cteOperateTranDtl
	WHERE wOperateTranRID = @pHRID
		AND wLastSeqNo = wSeqNo
	ORDER BY wSeqNo
END
GO
