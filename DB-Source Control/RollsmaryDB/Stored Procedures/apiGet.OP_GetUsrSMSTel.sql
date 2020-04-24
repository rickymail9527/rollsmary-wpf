SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [apiGet].[OP_GetUsrSMSTel] (
	/*
	版面:	營運管理Dtl
	Remark:  @SetTransferSMS_Operate function

	
	*/
	@pAgentCodeIn VARCHAR(14) = '',
	@pCustomerRid BIGINT = 0,
	@pType VARCHAR(10) = '',
	@pUserLineGrp NVARCHAR(10) = '',
	@pSMSType VARCHAR(50) = ''
	/*
		exec spq.GetUsrSMSTel '1000010180', 0, 'AGENT', '', 'SMS_STORE'
	*/
	)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT eus.wAgentCodeIn, eus.wCustomerRid, eus.wType, eus.wUserLineGrp, '+'+ eus.wDialCode +'-'+ eus.wTel AS wTel, eus.wSMSGrp
	FROM dbo.eUsrSMSTel eus
	INNER JOIN dbo.mUsrSMSGroup mus ON mus.wSMSGrp = eus.wSMSGrp AND mus.wType = eus.wType
	WHERE 
	@pType = eus.wType
	AND 
	(eus.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
	AND 
	(eus.wCustomerRid = @pCustomerRid OR @pCustomerRid = 0)
	AND 
	(eus.wUserLineGrp = @pUserLineGrp OR @pUserLineGrp = '')
	AND
	@pSMSType = mus.wSMSType
	AND
    eus.wStatus <> 'T'
	OPTION  ( RECOMPILE )
END


GO
