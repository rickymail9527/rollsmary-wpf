CREATE PROCEDURE [spq].[GetUoCapitalTranByAgentCodeInByDate]
(
	@pAgentCodeIn	VARCHAR(14),
	@pType			VARCHAR(2),
	@pDate			DATETIME,
	@pCurrCode		VARCHAR(30),
	@pLocationGrp	VARCHAR(30)
)
AS
BEGIN
	SELECT ct.RowID,ct.wCompNo,m.wCName AS wCompCName,ct.wTranType,ct.wAmount,
		   ct.wGrpTotAmt,ct.wRefNo,ct.wDayIssueInterest,ct.wCurDateTime,ct.wType,
		   ct.wAgentCodeIn,ct.wCurrCode,m.wLocationGrp AS wCompLocationGrp
	FROM dbo.eCapitalTran AS ct WITH (NOLOCK)
	LEFT OUTER JOIN dbo.mCompany AS m WITH (NOLOCK)
		ON m.wCompNo = ct.wCompNo
	WHERE (ct.wType = @pType) AND 
	      (ct.wAgentCodeIn = @pAgentCodeIn) AND 
	      (ct.wCurrCode = @pCurrCode AND ISNULL(@pCurrCode, '') = '') AND 
	      (m.wLocationGrp = @pLocationGrp OR ISNULL(@pLocationGrp, '') = '') AND 
	      ((@pDate IS NOT NULL AND ct.wCurDateTime <= @pDate) OR @pDate IS NULL)
END
