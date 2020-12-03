SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAgentTelDetail]
(
/*
	15.10 Get Agent Tel Detail [BO] 獲取戶口的電話詳情

	EXEC [apiGet].[Finance_GetAgentTelDetail] @pAgentCodeIn = '1000031235', @pDialCode = '86', @pTel = '77777777', 
	@pCrtTimestamp OUTPUT, @pActivateDt OUTPUT, @pLastResetPwDt OUTPUT, @pLastLoginDt OUTPUT
	@pErrCode = 0 OUTPUT, @pErrMsg = '' OUTPUT
*/
	@pAgentCodeIn	VARCHAR(14),
	@pDialCode      VARCHAR(5),
	@pTel			VARCHAR(20),

	@pCrtTimestamp  DATETIME2(7)    OUTPUT,
	@pActivateDt    DATETIME2(7)    OUTPUT,
	@pLastResetPwDt DATETIME2(7)    OUTPUT,
	@pLastLoginDt   DATETIME2(7)    OUTPUT,
	
	@pErrCode		INT				OUTPUT,
    @pErrMsg		NVARCHAR(200)	OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF ISNULL(@pAgentCodeIn,'') = '' OR ISNULL(@pDialCode,'') = '' OR ISNULL(@pTel,'') = '' BEGIN
		SET @pErrCode = 1000;
		SET @pErrMsg = 'ERR_REQUIRED_ATTR_MISSING';
		RAISERROR(@pErrMsg, 16, 1);
	END

	SELECT TOP(1)
		@pCrtTimestamp = wUpdDt
	FROM [RollsMary].[dbo].[eUsrSMSTel]
	WHERE wAgentCodeIn = @pAgentCodeIn
		AND wDialCode = @pDialCode 
		AND wTel = @pTel
		AND wSMSGrp = 'TEL_GRP_APP' 
		AND wStatus <> 'T'
	IF @@ROWCOUNT = 0 BEGIN
		SET @pErrCode = 1011
		SET @pErrMsg = 'ERR_INVALID_TEL'
		RAISERROR(@pErrMsg, 16, 1);
	END

	SELECT TOP(1)
		@pActivateDt = CrtTimestamp 
	FROM [SUNERP].[dbo].[FinanceAppsLoginInfo]
	WHERE AgentCodeIn = @pAgentCodeIn
		AND DialCode = @pDialCode 
		AND Tel = @pTel
		AND IsActive = 'Y'

	SELECT TOP(1) 
		@pLastResetPwDt = CrtTimestamp 
	FROM [SUNERP].[dbo].[FinanceAppsApiAuthTran]
	WHERE AgentCodeIn = @pAgentCodeIn
		AND DialCode = @pDialCode 
		AND Tel = @pTel
		AND ProcessType = 'BO_RESET_AGENT_PW' 
	ORDER BY CrtTimestamp DESC


	SELECT TOP(1)
		@pLastLoginDt = CrtTimestamp
	FROM [SUNERP].[dbo].[FinanceAppsAccountInfo]
	WHERE AgentCodeIn = @pAgentCodeIn
		AND DialCode = @pDialCode 
		AND Tel = @pTel
		AND ActionType = 'APPS_LOGIN'
		AND ActionStatus = 'S'
	ORDER BY CrtTimestamp DESC

END
GO
