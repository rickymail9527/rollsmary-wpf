
CREATE PROCEDURE [spq].[GetTelebetCustBal] (
	@pAgentCodeIn VARCHAR(14),
	@pCustomerRid BIGINT,
	@pType VARCHAR(20)
	)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT RowID,
		wType,
		wAgentCodeIn,
		wCustomerRid,
		wCurrCode,
		wAmount,
		wUpdDt
	FROM dbo.eTelebetCustBal etcb
	WHERE (
			etcb.wAgentCodeIn = @pAgentCodeIn
			OR @pAgentCodeIn = ''
			)
		AND (
			etcb.wCustomerRid = @pCustomerRid
			OR @pCustomerRid = 0
			)
		AND etcb.wType = @pType
END