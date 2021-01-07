CREATE PROCEDURE [spq].[GetUoChipTranByRowID]
(
	@pRowID		bigint
)
AS
BEGIN
	SELECT ct.RowID,ct.wCompNo,ct.wIOURefNo,ISNULL(mc.wCustCName,'') AS wDepositor,ct.wCashChip,m.wCName AS wCompCName,
		   ct.wCurDateTime,ct.wRefNo,u.wCName AS wUserName,ct.wRemark
	FROM
		eChipTran ct WITH (NOLOCK)
	LEFT JOIN
		mCompany m WITH (NOLOCK) ON m.wCompNo = ct.wCompNo
	LEFT JOIN
		mUsr u WITH (NOLOCK) ON ct.wUpdBy = u.RowID
	LEFT JOIN 
		mCustomer mc ON ct.wCustomerRid=mc.RowID
	WHERE ct.RowID = @pRowID
END
