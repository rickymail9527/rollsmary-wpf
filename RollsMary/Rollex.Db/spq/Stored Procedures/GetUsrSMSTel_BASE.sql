CREATE PROCEDURE [spq].[GetUsrSMSTel_BASE]
	@pAgentCodeIn varchar(14) = '',
	@pCustomerRid bigint = 0,
	@pType varchar(10) = '',
	@pUserLineGrp nvarchar(10) = '',
	@pSMSType varchar(50) = ''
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
	(@pSMSType = mus.wSMSType OR @pSMSType = '')
END