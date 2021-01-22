CREATE PROCEDURE [spq].[GetOperateOutsideComp](
    @pHRID AS BIGINT = - 1---  -1 為添加記錄
)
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
			otd.RowID, otd.wOperateTranRID, otd.wSeqNo, seq.wLastSeqNo
		FROM 
			eOperateTran ot
		INNER JOIN
			eOperateTranDtl otd on ot.RowID = otd.wOperateTranRID
		LEFT JOIN
    		cteOperateTranSeqNo seq ON ot.RowID = seq.wOperateTranRID
		LEFT JOIN
    		eOPerateTranDtl otdLast ON ot.RowID = otdLast.wOperateTranRID AND otdLast.wSeqNo = seq.wLastSeqNo
	),cteOperateComp AS(
		SELECT 
		otc.RowID, oc.wIsOutside
		FROM 
			eOperateTranComp otc
		INNER JOIN 
			mOperateComp oc on otc.wOperateCompRID = oc.RowID
		LEFT JOIN
			eOperateCompCredit occ ON otc.wOperateCompRID = occ.wOperateCompRID AND occ.wStatus = 'O'
	)

	SELECT COUNT(oc.RowID)
	FROM cteOperateTranDtl otd
	INNER JOIN eOperateTranComp otc
		ON otd.wOperateTranRID = otc.wOperateTranRID
	INNER JOIN cteOperateComp oc
		ON otc.wOperateCompRID = oc.RowID
	WHERE otd.wLastSeqNo = otd.wSeqNo
		AND otd.wOperateTranRID = @pHRID
		AND oc.wIsOutside = 'Y'
END
