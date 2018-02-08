
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetBPlayTranDtlInOut] @pBPlayTranDtlRID BIGINT
AS
BEGIN
	SET NOCOUNT ON;

	SELECT v.RowID
		,v.wBPlayTranDtlRID
		,v.wCurDateTime
		,v.wInOutType
		,v.wAmount
		,v.wCustFxRate
		,v.wCustFxRateDiv
		,v.wCustToCompFxRate
		,v.wCustToCompFxRateDiv
		,v.wCustToBPlaySiteFxRate
		,v.wCustToBPlaySiteFxRateDiv
		,v.wRemark
		,v.wCustomerRID
		,mCust.wCustCName
		,ft.wCustExtID
		,ft.wCustExtName
		,v.wRefNo
		,v.wExpType
		,v.wUpdBy
		,p.wCName
		,v.wUpdDt
	FROM dbo.eBPlayTranDtlInOut AS v
	LEFT OUTER JOIN dbo.mCustomer AS mCust
		ON mCust.RowID = v.wCustomerRID
	LEFT OUTER JOIN dbo.mUsr AS p
		ON p.RowID = v.wUpdBy
	INNER JOIN dbo.eBPlayTranDtl AS ftd
		ON v.wBPlayTranDtlRID = ftd.RowID
	INNER JOIN dbo.eBPlayTran AS ft
		ON ftd.wBPlayTranRID = ft.RowID
	WHERE v.wBPlayTranDtlRID = @pBPlayTranDtlRID
	AND wInOutType = 'TIPS'
END