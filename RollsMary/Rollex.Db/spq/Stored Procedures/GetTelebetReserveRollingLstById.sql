
CREATE PROCEDURE [spq].[GetTelebetReserveRollingLstById] (@pCustomerID VARCHAR(25))
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT mctl.RowID,
		mctl.wAgentCodeIn,
		(CASE WHEN ma.wAgentCode_Old = '' THEN ma.wAgentCode ELSE ma.wAgentCode_Old END) as wAgentCode,
		mctl.wCustomerID,
		mc.wTelbCustomerNumID,
		mctl.wType,
		mctl.wRolling,
		mctl.wCompNo,
		mctl.wCustomerRid,
		mctl.wTelSMS,
		mctl.wCurrCode,
		mctl.wActivationDt
	FROM dbo.mCustomerTelebetLog mctl
	LEFT JOIN dbo.mCustomer mc ON mctl.wCustomerRid = mc.RowID
	LEFT JOIN dbo.mAgent ma ON mctl.wAgentCodeIn = ma.wAgentCodeIn
	WHERE mctl.wCustomerID = @pCustomerID
		AND mctl.wType = 'RESERVATION'
		AND mctl.wRequestStatus = 'I'
END