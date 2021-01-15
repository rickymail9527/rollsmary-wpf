CREATE PROCEDURE [spq].[GetChipTranByAgentCodeCage]
(
	@pAgentCode nvarchar(20),
	@pCompNo	int, 
	@pType		varchar(50),
	@pYearMth	varchar(6)
)
AS
BEGIN
	DECLARE @_FmDateTime AS DATETIME = CONVERT(DATETIME,@pYearMth + '01');
	SET @_FmDateTime = ISNULL(@_FmDateTime, DATEADD(HOUR,8 ,GETUTCDATE()));
	DECLARE @_ToDateTime AS DATETIME = DATEADD(MONTH,1,@_FmDateTime);
	SELECT	ct.RowID,ct.wCompNo,m.wCName AS wCompCName,a.wAgentCode,a.wCName AS wAgentCName,ISNULL(mc.wCustCName,'') AS wDepositor,
			ct.wTranType,ct.wCashChip,ct.wTotSetAmt_Cash, ct.wGrpTotAmt_Cash,ct.wCurDateTime,ct.wRefNo
	FROM
		eChipTran ct WITH (NOLOCK)
	LEFT JOIN
		mCompany m WITH (NOLOCK) ON m.wCompNo = ct.wCompNo
	LEFT JOIN
		mAgent a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN 
		mCustomer mc ON ct.wCustomerRid=mc.RowID
	WHERE (m.wCompNo = @pCompNo OR @pCompNo = 0)
		AND (a.wAgentCode = @pAgentCode OR a.wAgentCode_Old = @pAgentCode)
		AND ct.wType = @pType
		AND ct.wCurDateTime BETWEEN @_FmDateTime AND @_ToDateTime
	ORDER BY ct.wCurDateTime
END
