SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




CREATE VIEW [dbo].[vwForeignTranDtlInOut]
AS
SELECT        v.RowID, v.wForeignTranDtlRID, v.wCurDateTime, v.wInOutType, v.wAmount, v.wCustFxRate, v.wCustFxRateDiv, v.wCustToCompFxRate, v.wCustToCompFxRateDiv, 
              v.wCustToForeignSiteFxRate, v.wCustToForeignSiteFxRateDiv, v.wRemark, v.wCustomerRID, mCust.wCustCName, ft.wCustExtID, ft.wCustExtName, 
              v.wForeignTourNo, v.wExpType, fexp.wTitle AS wExpTypeCName, v.wUpdBy, p.wCName, v.wUpdDt
FROM            dbo.eForeignTranDtlInOut AS v 
				LEFT OUTER JOIN dbo.mCustomer AS mCust ON mCust.RowID = v.wCustomerRID 
				LEFT OUTER JOIN dbo.mUsr AS p ON p.RowID = v.wUpdBy 
				INNER JOIN dbo.eForeignTranDtl AS ftd ON v.wForeignTranDtlRID = ftd.RowID 
				INNER JOIN dbo.eForeignTran AS ft ON ftd.wForeignTranRID = ft.RowID 
				LEFT JOIN dbo.mLookUp AS fexp ON fexp.wType = 'FOREIGN_EXPTYPE' AND fexp.wCode = v.wExpType






GO
