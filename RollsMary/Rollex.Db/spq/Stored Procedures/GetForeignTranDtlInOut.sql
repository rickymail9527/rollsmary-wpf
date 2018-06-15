CREATE PROCEDURE [spq].[GetForeignTranDtlInOut]
(
	@pRefNo		varchar(20),
	@pForeignTourNo varchar(20)
)
AS
BEGIN    
	SELECT v.RowID, v.wForeignTranDtlRID, ft.wCustCName, ft.wRefNo, v.wCurDateTime, v.wInOutType, v.wAmount, v.wCustFxRate, v.wCustFxRateDiv, v.wCustToCompFxRate, v.wCustToCompFxRateDiv, 
           v.wCustToForeignSiteFxRate, v.wCustToForeignSiteFxRateDiv, v.wRemark, v.wCustomerRID, ft.wCustExtID, ft.wCustExtName, 
           v.wForeignTourNo, v.wExpType, v.wUpdBy, v.wUpdDt, p.wCName
		FROM dbo.eForeignTranDtlInOut AS v		
			 INNER JOIN dbo.eForeignTranDtl AS ftd ON v.wForeignTranDtlRID = ftd.RowID 
			 INNER JOIN dbo.eForeignTran AS ft ON ftd.wForeignTranRID = ft.RowID 
			 LEFT OUTER JOIN dbo.mUsr AS p ON p.RowID = v.wUpdBy
		WHERE v.wForeignTourNo = @pForeignTourNo AND ft.wRefNo = @pRefNo
END