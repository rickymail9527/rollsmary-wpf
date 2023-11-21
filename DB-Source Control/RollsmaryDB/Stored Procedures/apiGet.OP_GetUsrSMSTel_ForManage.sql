SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [apiGet].[OP_GetUsrSMSTel_ForManage]
/*
	版面:	營運管理Dtl
	Remark:  @SetTransferSMS_Operate function	
*/

	@pUserLineGrp nvarchar(10) = '',
	@pSMSType varchar(50) = '',
	@pLvlAgentCodeIn varchar(14) = '',
	@pCompNo int = 0
AS
BEGIN
	SET NOCOUNT ON;

	SELECT '+'+ eus.wDialCode +'-'+ eus.wTel AS wTel
	FROM dbo.eUsrSMSTel eus
	INNER JOIN dbo.mUsrSMSGroup mus ON mus.wSMSGrp = eus.wSMSGrp AND mus.wType = eus.wType
	WHERE 
	eus.wType = 'MANAGE'
	AND 
	(ISNULL(eus.wUserLineGrp,'') = @pUserLineGrp)
	AND
	@pSMSType = mus.wSMSType
	AND
	(eus.wManageLvlAgentCodeIn = @pLvlAgentCodeIn OR @pLvlAgentCodeIn = '' OR ISNULL(eus.wManageLvlAgentCodeIn,'') = '')
	AND (mus.wCompNo = @pCompNo OR mus.wCompNo = 0)
	AND eus.wStatus <>'T'
	GROUP BY eus.wDialCode, eus.wTel
END



GO
