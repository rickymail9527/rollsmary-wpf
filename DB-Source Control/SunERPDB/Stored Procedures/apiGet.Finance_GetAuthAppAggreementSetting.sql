SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAuthAppAggreementSetting]
(
		
	@pAgentCodeIn		VARCHAR(14) = '',
	@pDialCode 			VARCHAR(5) = '',
	@pTel	  			VARCHAR(20) = ''
	
	/*
	   Finance App
	   12.5 Get Accept App Auth Perm Agreement 授權人-獲取Apps授權人權限協議設置

	   EXEC [apiGet].[Finance_GetAuthAppAggreementSetting] '10000000015857', '852' , '91118888'
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	SELECT TOP 1 DialCode,
            Tel,
            AgentCodeIn,
            IsActive,
            AcceptAuthAgreement,
            UpdBy,
            UpdDT 
	FROM SUNERP.dbo.FinanceAppsLoginInfo 
	WHERE DialCode = @pDialCode AND Tel = @pTel AND AgentCodeIn = @pAgentCodeIn AND IsActive = 'Y'

END
GO
