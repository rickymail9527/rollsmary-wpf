SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [dbo].[vwFBPlayTranDtlInOut]
AS
SELECT        v.RowID, v.wFBPlayTranDtlRID, v.wCurDateTime, v.wInOutType, v.wAmount, v.wCustFxRate, v.wCustFxRateDiv, v.wCustToCompFxRate, v.wCustToCompFxRateDiv, 
                         v.wCustToFBPlaySiteFxRate, v.wCustToFBPlaySiteFxRateDiv, v.wRemark, v.wCustomerRID, mCust.wCustCName, ft.wCustExtID, ft.wCustExtName, v.wRefNo, 
                         v.wExpType, fexp.wTitle AS wExpTypeCName, v.wUpdBy, p.wCName, v.wUpdDt
FROM            dbo.eFBPlayTranDtlInOut AS v LEFT OUTER JOIN
                         dbo.mCustomer AS mCust ON mCust.RowID = v.wCustomerRID LEFT OUTER JOIN
                         dbo.mUsr AS p ON p.RowID = v.wUpdBy INNER JOIN
                         dbo.eFBPlayTranDtl AS ftd ON v.wFBPlayTranDtlRID = ftd.RowID INNER JOIN
                         dbo.eFBPlayTran AS ft ON ftd.wFBPlayTranRID = ft.RowID LEFT OUTER JOIN
                         dbo.mLookUp AS fexp ON fexp.wType = 'FOREIGN_EXPTYPE' AND fexp.wCode = v.wExpType

GO
