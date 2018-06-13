CREATE PROCEDURE [spq].[GetCompEnquiryTel]
	@pCompNo int = 0
AS
BEGIN
	SET NOCOUNT ON;

	SELECT '+'+ eus.wDialCode +'-'+ eus.wTel AS wTel
	FROM dbo.eUsrSMSTel eus
	WHERE 
	eus.wType = 'MANAGE'
	AND eus.wSMSGrp = 'SMS_GRP_MANAGE_ENQUIRYTEL_'+ CAST(@pCompNo AS varchar(10))
END