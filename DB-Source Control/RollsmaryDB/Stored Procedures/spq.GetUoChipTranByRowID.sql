SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUoChipTranByRowID]
(
	@pRowID		bigint
)
AS
BEGIN
	;WITH cteAllChipTran AS (
		SELECT RowID, wCompNo, wIOURefNo, wCashChip, wCurDateTime, wRefNo, wRemark, wUpdBy, wCustomerRid 
		FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wIOURefNo, wCashChip, wCurDateTime, wRefNo, wRemark, wUpdBy, wCustomerRid 
		FROM arch.vwChipTran AS vct WITH (nolock) 
	)
	SELECT ct.RowID,ct.wCompNo,ct.wIOURefNo,ISNULL(mc.wCustCName,'') AS wDepositor,ct.wCashChip,m.wCName AS wCompCName,
		   ct.wCurDateTime,ct.wRefNo,u.wCName AS wUserName,ct.wRemark
	FROM
		cteAllChipTran ct WITH (NOLOCK)
	LEFT JOIN
		mCompany m WITH (NOLOCK) ON m.wCompNo = ct.wCompNo
	LEFT JOIN
		mUsr u WITH (NOLOCK) ON ct.wUpdBy = u.RowID
	LEFT JOIN 
		mCustomer mc ON ct.wCustomerRid=mc.RowID
	WHERE ct.RowID = @pRowID
END
GO
