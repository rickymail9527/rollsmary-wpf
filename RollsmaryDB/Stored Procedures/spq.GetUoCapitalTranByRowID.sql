SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUoCapitalTranByRowID]
(
	@pRowId		BIGINT
)
AS
BEGIN
	;WITH cteAllCapitalTran AS (
		SELECT RowID, wAmount, wGrpTotAmt, wCurDateTime, wTranType, wDayIssueInterest, wRemark, wCompNo, wAgentCodeIn, wUpdBy, wCustomerRid
		FROM dbo.eCapitalTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wAmount, wGrpTotAmt, wCurDateTime, wTranType, wDayIssueInterest, wRemark, wCompNo, wAgentCodeIn, wUpdBy, wCustomerRid 
		FROM arch.vwCapitalTran AS vct WITH (nolock) 
	)
	SELECT ct.RowID,ISNULL(mc.wCustCName, '') AS wDepositor,ct.wAmount,ct.wGrpTotAmt,a.wCName AS wAgentCName,m.wCName AS wCompCName,
		   ct.wCurDateTime,ct.wTranType,ct.wDayIssueInterest,u.wCName AS wUserName,ct.wRemark
	FROM cteAllCapitalTran AS ct WITH (NOLOCK)
	LEFT OUTER JOIN dbo.mCompany AS m WITH (NOLOCK)
		ON m.wCompNo = ct.wCompNo
	LEFT OUTER JOIN dbo.mAgent AS a WITH (NOLOCK)
		ON ct.wAgentCodeIn = a.wAgentCodeIn
	LEFT OUTER JOIN dbo.mUsr AS u WITH (NOLOCK)
		ON ct.wUpdBy = u.RowID
	LEFT OUTER JOIN dbo.mCustomer AS mc
		ON ct.wCustomerRid = mc.RowID	
	WHERE @pRowId = ct.RowID
END

GO
