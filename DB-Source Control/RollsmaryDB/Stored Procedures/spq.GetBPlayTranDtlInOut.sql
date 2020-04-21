SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetBPlayTranDtlInOut] @pBPlayTranDtlRID BIGINT
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteAllBplayTran
	AS (
	   SELECT RowID, wCustExtID, wCustExtName FROM dbo.eBPlayTran AS ebpt WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wCustExtID, wCustExtName FROM arch.vwBPlayTran AS vbpt WITH (NOLOCK)
	)
	,cteAllBplayTranDtl
	AS (
	   SELECT RowID, wBPlayTranRID FROM dbo.eBPlayTranDtl AS ebptd WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wBPlayTranRID FROM arch.vwBPlayTranDtl AS vbptd WITH (NOLOCK)
	)
	,cteAllBPlayTranDtlInOut
	AS (
	   SELECT RowID, wBPlayTranDtlRID, wCurDateTime, wInOutType, wAmount, wCustFxRate, wCustFxRateDiv, wCustToCompFxRate,
	   wCustToCompFxRateDiv, wCustToBPlaySiteFxRate, wCustToBPlaySiteFxRateDiv, wRemark, wCustomerRID, wRefNo, wExpType,
	   wUpdBy, wUpdDt 
	   FROM dbo.eBPlayTranDtlInOut AS ebptdio WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wBPlayTranDtlRID, wCurDateTime, wInOutType, wAmount, wCustFxRate, wCustFxRateDiv, wCustToCompFxRate,
	   wCustToCompFxRateDiv, wCustToBPlaySiteFxRate, wCustToBPlaySiteFxRateDiv, wRemark, wCustomerRID, wRefNo, wExpType,
	   wUpdBy, wUpdDt  
	   FROM arch.vwBPlayTranDtlInOut AS vbptdio WITH (NOLOCK)
	)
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
	FROM cteAllBPlayTranDtlInOut AS v
	LEFT OUTER JOIN dbo.mCustomer AS mCust
		ON mCust.RowID = v.wCustomerRID
	LEFT OUTER JOIN dbo.mUsr AS p
		ON p.RowID = v.wUpdBy
	INNER JOIN cteAllBplayTranDtl AS ftd
		ON v.wBPlayTranDtlRID = ftd.RowID
	INNER JOIN cteAllBplayTran AS ft
		ON ftd.wBPlayTranRID = ft.RowID
	WHERE v.wBPlayTranDtlRID = @pBPlayTranDtlRID
	AND (v.wInOutType = 'TIPS' OR v.wInOutType = 'CASH') -- 2018-12-28：OP#4997，加多一種類型“取現”
END


GO
