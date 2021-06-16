SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[POKER_AgentLogin]
/*
	版面: API
*/
(
    @pAreaCode VARCHAR(15),
	@pPhoneNo VARCHAR(64),
	@pPassword VARCHAR(50),
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
	
	/*
	DECLARE @pErrCode INT,
	        @pErrMsg NVARCHAR(200);
	EXEC [apiGet].[SCM_ActionCageLogin] @pLoginID = 'lily',               -- varchar(15)
	                                    @pLoginPW = 'jr1IR3PSSWebnxjrgDbzd20wO3Q=',               -- varchar(64)
	                                    @pErrCode = @pErrCode OUTPUT, -- int
	                                    @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

	select @pErrCode, @pErrMsg
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	
	SET @pErrCode = 0
	SET @pErrMsg = ''

	SELECT eust.RowID AS ID, 
	ma.wType AS AgentType, 
	ma.wAgentCode AS AgentCode, 
	ma.wAgentCode_Old AS AgentCodeOld, 
	(CASE WHEN ma.wType = 'AUTH' THEN ma.wAgentCodeIn ELSE '' END) AS AuthAgentCodeIn,
	(CASE WHEN ma.wType = 'AUTH' THEN ma.wUpLvlAgentCodeIn ELSE ma.wAgentCodeIn END) AS AgentCodeIn,
	ma.wCName AS AgentCName,
	ma.wEName AS AgentEName,
	ma.wAgentCode_Display AS AgentCode_Display
	FROM RollsMary.dbo.eUsrSMSTel AS eust
	INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = eust.wAgentCodeIn
	WHERE eust.wDialCode = @pAreaCode AND eust.wTel = @pPhoneNo
	AND ISNULL(ma.wAuthIdentity,'') <> 'MDBOSS' AND eust.wSMSGrp = 'TEL_GRP_TEL'
	AND eust.wStatus <> 'T'


END
GO
