SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSFlowSet]
	@pLineGrp nvarchar(10) = '',
	@pSMSType varchar(50) = ''
AS
BEGIN
	SET NOCOUNT ON;
	SELECT
		sfs.TemplateType, sfs.FlowType, sfs.FollowTeamStatus, sfs.FollowUsrStatus, sfs.DeptCode, sfs.RecipientType, sfs.FollowIsMain, sfs.Sender
	FROM dbo.SMSFlowSet AS sfs
	WHERE @pLineGrp = sfs.LineGrp
		AND @pSMSType = sfs.SMSType
		AND sfs.RecStatus = 'A'
END



GO
