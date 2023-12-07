
CREATE PROCEDURE [spq].[GetMonthlyInterest_MissingSMS] (
	@pYearMonth VARCHAR(6) = ''
	/*
		Re-Gen missing SMS
	*/
	)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT ect.RowID 
	FROM dbo.eMonthlyInterest emi 
	INNER JOIN dbo.eChipTran ect ON ect.wGuid = emi.wGuid AND ect.wAgentCodeIn = emi.wAgentCodeIn
	LEFT JOIN dbo.eSMS es ON es.wReferRid = ect.RowID  AND es.wType = 'SMS_STORE' AND es.wSendType = 'AGENT'
	WHERE emi.wYearMth = @pYearMonth AND emi.wStatus = 'S'
	AND ect.wTranType = 'CS'
	AND es.RowID IS NULL
END