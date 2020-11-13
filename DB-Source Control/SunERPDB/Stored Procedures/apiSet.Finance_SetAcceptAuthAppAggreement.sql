SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[Finance_SetAcceptAuthAppAggreement]
(
		
	@pAgentCodeIn		VARCHAR(14) = '',
	@pDialCode 			VARCHAR(5) = '',
	@pTel	  			VARCHAR(20) = '',
	@pIsAgree			NVARCHAR(1) = '',
	@pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT
	
	/*
	   Finance App
	   12.4 Set Accept App Auth Perm Agreement 授權人-設置接受Apps授權人權限協議

	   EXEC [apiSet].[Finance_SetAcceptAppAuthPermAgreement] '10000000015857', '852' , '91118888', 'Y', 0, '1'
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	SET @pErrCode = 0
	SET @pErrMsg = ''

	IF(SELECT COUNT(*) FROM SUNERP.dbo.FinanceAppsLoginInfo falid WHERE falid.AgentCodeIn = @pAgentCodeIn) <= 0
	BEGIN
		SET @pErrCode = 4004;
		SET @pErrMsg = 'ERR_AGENT_NOT_FOUND';
		RAISERROR(@pErrMsg,16,1);
	END
	ELSE IF(SELECT COUNT(*) FROM SUNERP.dbo.FinanceAppsLoginInfo falid 
		WHERE falid.DialCode = @pDialCode AND falid.Tel = @pTel) <= 0
	BEGIN
		SET @pErrCode = 8004;
		SET @pErrMsg = 'ERR_TEL_NOT_EXISTS';
		RAISERROR(@pErrMsg,16,1);
	END
	ELSE IF(SELECT COUNT(*) FROM SUNERP.dbo.FinanceAppsLoginInfo falid 
		WHERE falid.DialCode = @pDialCode AND falid.Tel = @pTel AND falid.AgentCodeIn = @pAgentCodeIn AND falid.IsActive = 'Y') <= 0
	BEGIN
		SET @pErrCode = 8004;
		SET @pErrMsg = 'ERR_NO_RELATION_BETWEEN_TEL_AND_AGENT';
		RAISERROR(@pErrMsg,16,1);
	END
	ELSE IF(@pIsAgree <> 'Y' AND @pIsAgree <> 'N') 
	BEGIN
		SET @pErrCode = 7018;
		SET @pErrMsg = 'ERR_INVALID_INPUT';
		RAISERROR(@pErrMsg,16,1);
	END

	UPDATE SUNERP.dbo.FinanceAppsLoginInfo 
	SET AcceptAuthAgreement = @pIsAgree
	WHERE DialCode = @pDialCode AND Tel = @pTel AND AgentCodeIn = @pAgentCodeIn AND IsActive = 'Y'

	SELECT * FROM SUNERP.dbo.FinanceAppsLoginInfo 
	WHERE DialCode = @pDialCode AND Tel = @pTel AND AgentCodeIn = @pAgentCodeIn AND IsActive = 'Y'

END

GO
