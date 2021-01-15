SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		tinsley.lau
-- Create date: 28/11/2017
-- Description:	這個API 是為了sunpeople crm 在get 數據時使用做的前置檢測 : 
--				需要要同時滿足以下的條件 : 
--				1. action code 是正確的
--				2. 這個 action code 的 user account, 需要擁有使用查詢 - 查數易的權限 
-- =============================================
CREATE PROCEDURE [apiGet].[SUNCRM_GetUsr]
	-- Add the parameters for the stored procedure here
	@pActionCode varchar(64),
	@pAgentCodeIn VARCHAR(14) = ''
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sIsVLineAgent VARCHAR(1) = 'N'

	IF (@pAgentCodeIn <> '')
	BEGIN
		IF (
		SELECT 1 
		FROM dbo.mAgent ma
		WHERE ma.wAgentCodeIn = @pAgentCodeIn
			AND ma.wLineGrp = 'V') = 1
		BEGIN
			SET @sIsVLineAgent = 'Y'
		END
	END

	--select @pActionCode return;

	SELECT usr.wUsrId, usr.wCName,
	CASE 
	WHEN (usr.wDept = 'DEVELOP' AND @sIsVLineAgent = 'Y') THEN
		'false'
	WHEN (mrf.wRoleCd is not null) THEN
		'true' 
	ELSE 
		'false'
	END AS has_permission
	FROM mUsr usr
	LEFT JOIN dbo.mRoleFunction mrf on mrf.wRoleCd = usr.wRoleCd and mrf.wFunctionCd = 'AGENT_SUMMARY' and mrf.wActionType = 'SEARCH' and mrf.wStatus = 'A'
	WHERE usr.wActionCode = @pActionCode;

END
GO
