SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[OP_GetUsrSMSGroupBySMSType]
	/*
	版面:	營運管理Dtl
	Remark: 營運Send SMS時找到SMS 有管理層的信息, @SetTransferSMS_Operate function

	EXEC [apiGet].[OP_GetUsrSMSGroupBySMSType] 'AGENT', 0, 'SMS_OPERATE_OPEN'
    EXEC [apiGet].[OP_GetUsrSMSGroupBySMSType] 'AGENT', 0, 'SMS_OPERATE_OPENCONT'	
	*/
	@pType varchar(10) = '',
	@pCompNo int = 0, 
	@pSMSType varchar(50) = ''
AS
BEGIN
	SET NOCOUNT ON;

	SELECT mus.wCompNo, mus.wSMSGrp , mus.wDesc, mus.wType FROM dbo.mUsrSMSGroup mus 
	WHERE 
		@pType = mus.wType 
	AND @pSMSType = mus.wSMSType 
	AND (@pCompNo = mus.wCompNo OR @pCompNo = 0)

END


GO
