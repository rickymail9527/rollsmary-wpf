SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetForeignTranDtlInOut]
(
	@pRefNo		varchar(20),
	@pForeignTourNo varchar(20)
)
AS
BEGIN    
	WITH cteAllForeignTran AS (
	   SELECT eft.wCustCName, eft.wRefNo, eft.wCustExtID, eft.wCustExtName, eft.RowID FROM dbo.eForeignTran AS eft
	   UNION ALL
	   SELECT vft.wCustCName, vft.wRefNo, vft.wCustExtID, vft.wCustExtName, vft.RowID FROM arch.vwForeignTran AS vft
	),
	cteAllForeignTranDtl AS (
		  SELECT RowID, wForeignTranRID FROM dbo.eForeignTranDtl AS eftd
		  UNION ALL
		  SELECT RowID, wForeignTranRID FROM arch.vwForeignTranDtl AS vftd
	),
	cteAllForeignTranDtlInOut AS (
		  SELECT RowID, wForeignTranDtlRID, wCurDateTime, wInOutType, wAmount, wCustFxRate, wCustFxRateDiv,
		  wCustToCompFxRate, wCustToCompFxRateDiv, wCustToForeignSiteFxRate, wCustToForeignSiteFxRateDiv,
		  wRemark, wCustomerRID, wForeignTourNo, wExpType, wUpdBy, wUpdDt FROM dbo.eForeignTranDtlInOut AS eftdio
		  UNION ALL
		  SELECT RowID, wForeignTranDtlRID, wCurDateTime, wInOutType, wAmount, wCustFxRate, wCustFxRateDiv,
		  wCustToCompFxRate, wCustToCompFxRateDiv, wCustToForeignSiteFxRate, wCustToForeignSiteFxRateDiv,
		  wRemark, wCustomerRID, wForeignTourNo, wExpType, wUpdBy, wUpdDt FROM arch.vwForeignTranDtlInOut AS vftdio
	)
	SELECT v.RowID, v.wForeignTranDtlRID, ft.wCustCName, ft.wRefNo, v.wCurDateTime, v.wInOutType, v.wAmount, v.wCustFxRate, v.wCustFxRateDiv, v.wCustToCompFxRate, v.wCustToCompFxRateDiv, 
           v.wCustToForeignSiteFxRate, v.wCustToForeignSiteFxRateDiv, v.wRemark, v.wCustomerRID, ft.wCustExtID, ft.wCustExtName, 
           v.wForeignTourNo, v.wExpType, v.wUpdBy, v.wUpdDt, p.wCName
		FROM cteAllForeignTranDtlInOut AS v		
			 INNER JOIN cteAllForeignTranDtl AS ftd ON v.wForeignTranDtlRID = ftd.RowID 
			 INNER JOIN cteAllForeignTran AS ft ON ftd.wForeignTranRID = ft.RowID 
			 LEFT OUTER JOIN dbo.mUsr AS p ON p.RowID = v.wUpdBy
		WHERE v.wForeignTourNo = @pForeignTourNo AND ft.wRefNo = @pRefNo
END

GO
