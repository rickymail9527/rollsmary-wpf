SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[OP_GetCompEnquiryTel]
	/*
	版面:	營運管理Dtl
	Remark: 營運Send SMS時找到CompEnquiryTel的信息, @SetTransferSMS_Operate function
	
	EXEC [apiGet].[OP_GetCompEnquiryTel] 10
	*/

	@pCompNo int = 0
AS
BEGIN
	SET NOCOUNT ON;

	SELECT '+'+ eus.wDialCode +'-'+ eus.wTel AS wTel
	FROM dbo.eUsrSMSTel eus
	WHERE 
	eus.wType = 'MANAGE'
	AND eus.wSMSGrp = 'SMS_GRP_MANAGE_ENQUIRYTEL_'+ CAST(@pCompNo AS varchar(10))
	AND eus.wStatus <> 'T'
END


GO
