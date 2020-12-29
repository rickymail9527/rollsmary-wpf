SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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
			   '' AS wType, otds.wCompCapital AS wCapital
		FROM dbo.eOperateTranSettleDtl otsd
		LEFT JOIN dbo.eOperateTranDtl otd ON otd.RowID = otsd.wOperateTranDtlRID
		LEFT JOIN cteOperateComp opc ON opc.RowID = otsd.wOperateCompRID
		LEFT JOIN dbo.eOperateTranSettle ots ON ots.wOperateTranRID = @pOperateTranRID AND ots.wOperateCompRID = otsd.wOperateCompRID
		LEFT JOIN dbo.eOperateTranDtlSection otds ON otds.wOperateTranDtlRID = otd.RowID AND otds.wSectionNo = otsd.wSectionNo
		WHERE otd.wOperateTranRID = @pOperateTranRID
	)

	SELECT wCName, wSeqNo, wSectionNo, wRatio, wCommissionHKD, wRealWinLossHKD, wWinLossHKD, wCommissionHKD_Total, wRealWinLossHKD_Total, wType, wCapital
	FROM cteOperateTranSettle
END
GO
