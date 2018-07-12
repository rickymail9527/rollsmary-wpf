CREATE PROCEDURE [spq].[GetOperateTranSettleDtlByOperateTranRID](
	/*
		版面:	運營管理Dtl
		Remark: 獲取結算詳情

		EXEC [spq].[GetOpearateTranSettleDtlByOperateTranRID] 10123 
	*/

	@pOperateTranRID	BIGINT = 0
)
AS
BEGIN
    SET NOCOUNT ON;

	WITH cteOperateComp AS(
	    SELECT
			oc.RowID, oc.wCName as wCompCName
		FROM  
    		mOperateComp oc
	),cteMaxStep AS(
		SELECT otdc.wOperateTranRID,otdc.wSeqNo,otdc.wSectionNo,MAX(otdc.wStep) AS wStep
		FROM dbo.eOperateTranDtlCapital otdc
		WHERE wOperateTranRID = @pOperateTranRID AND 
			  wType <> 'WINLOSS' --算加彩后的本金
		GROUP BY otdc.wOperateTranRID,otdc.wSeqNo,otdc.wSectionNo
	),cteCapital AS(
		SELECT otdc.wOperateTranDtlRID,otdc.wSectionNo,otdc.wCurCapital
		FROM dbo.eOperateTranDtlCapital otdc
		INNER JOIN cteMaxStep ms ON ms.wOperateTranRID = otdc.wOperateTranRID AND ms.wSeqNo = otdc.wSeqNo AND ms.wSectionNo = otdc.wSectionNo AND ms.wStep = otdc.wStep
		WHERE otdc.wOperateTranRID = @pOperateTranRID
	),cteOperateTranSettle AS(
		SELECT
			(opc.wCompCName) as wCName, '' AS wSeqNo, '' AS wSectionNo, 0 AS wRatio, ots.wCommissionHKD, ots.wRealWinLossHKD,
			(ots.wCommissionHKD + ots.wRealWinLossHKD) AS wWinLossHKD,
			ots.wCommissionHKD AS wCommissionHKD_Total,
			(ots.wRealWinLossHKD + ots.wRealWinLossDiffHKD) as wRealWinLossHKD_Total,
			ots.wType, 0 AS wCapital
		FROM  
			eOperateTranSettle as ots
		LEFT JOIN 
			cteOperateComp as opc on ots.wOperateCompRID = opc.RowID
		WHERE ots.wOperateTranRID = @pOperateTranRID AND ots.wType IN ('CUST','TEMP_CUST')

		UNION ALL

		SELECT (opc.wCompCName) as wCName, otd.wSeqNo AS wSeqNo, otsd.wSectionNo AS wSectionNo, ISNULL(otsd.wRatio,0) AS wRatio, otsd.wCommissionHKD, otsd.wRealWinLossHKD, 
			   (otsd.wCommissionHKD + otsd.wRealWinLossHKD) AS wWinLossHKD,
		       ots.wCommissionHKD AS wCommissionHKD_Total,
			   (ots.wRealWinLossHKD + ots.wRealWinLossDiffHKD) as wRealWinLossHKD_Total, 
			   '' AS wType, oc.wCurCapital AS wCapital
		FROM dbo.eOperateTranSettleDtl otsd
		LEFT JOIN dbo.eOperateTranDtl otd ON otd.RowID = otsd.wOperateTranDtlRID
		LEFT JOIN cteOperateComp opc ON opc.RowID = otsd.wOperateCompRID
		LEFT JOIN dbo.eOperateTranSettle ots ON ots.wOperateTranRID = @pOperateTranRID AND ots.wOperateCompRID = otsd.wOperateCompRID
		LEFT JOIN cteCapital oc ON oc.wOperateTranDtlRID = otd.RowID AND oc.wSectionNo = otsd.wSectionNo
		WHERE otd.wOperateTranRID = @pOperateTranRID
	)

	SELECT wCName, wSeqNo, wSectionNo, wRatio, wCommissionHKD, wRealWinLossHKD, wWinLossHKD, wCommissionHKD_Total, wRealWinLossHKD_Total, wType, wCapital
	FROM cteOperateTranSettle
END