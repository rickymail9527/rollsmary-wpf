SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Finance_CheckTempAgentPasswordStatus]
(
/*
	Remark: 1.8.23 Set Request Id 需要一次性密碼認證請求 – 臨時密碼 (sysFunction = BO_TEMP_AGENT_PW)

	DECLARE @pErrCode INT = 0, @pErrMsg NVARCHAR(200)  = ''
	EXEC [apiGet].[Finance_CheckTempAgentPasswordStatus] '10000000015858', '852' , '91118888' , @pErrCode OUTPUT, @pErrMsg OUTPUT
	SELECT @pErrCode, @pErrMsg

*/
	@pAgentCodeIn		VARCHAR(14),
	@pDialCode			VARCHAR(5),
	@pTel				VARCHAR(20),

    @pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	
	SET @pErrCode = 0
	SET @pErrMsg = ''

	BEGIN

		IF ISNULL(@pAgentCodeIn,'') = '' OR ISNULL(@pDialCode,'') = '' OR ISNULL(@pTel,'') = '' 		
		BEGIN
			SET @pErrCode = 1000;
			SET @pErrMsg = 'ERR_REQUIRED_ATTR_MISSING';
			RETURN
		END

		IF NOT EXISTS (SELECT TOP(1) 1 FROM Rollsmary.dbo.mAgent m WHERE m.wAgentCodeIn = @pAgentCodeIn)
		BEGIN
			SET @pErrCode = 4004;
			SET @pErrMsg = 'ERR_AGENT_NOT_FOUND';
			RETURN
		END	

		IF NOT EXISTS (SELECT TOP(1) 1 FROM [Rollsmary].[dbo].[eUsrSMSTel] eUST 
					WHERE eUST.wAgentCodeIn = @pAgentCodeIn AND eUST.wDialCode = @pDialCode AND eUST.wTel = @pTel AND
					eUST.wStatus = 'A' AND eUST.wSMSGrp = 'TEL_GRP_APP')
		BEGIN
			SET @pErrCode = 8020;
			SET @pErrMsg = 'ERR_RECORDS_NOT_EXISTS';
			RETURN
		END	

		IF EXISTS (SELECT TOP(1) 1 FROM SUNERP.dbo.FinanceAppsLoginInfo ali 
					WHERE ali.AgentCodeIn = @pAgentCodeIn  
					AND ali.DialCode = @pDialCode 
					AND ali.Tel = @pTel 
					AND	ali.IsActive = 'Y')
		BEGIN
			SET @pErrCode = 8020;
			SET @pErrMsg = 'ERR_RECORDS_NOT_EXISTS';
			RETURN
		END	
		
		SELECT ma.wAgentCode,
               ma.wAgentCodeIn,
               ma.wCName,
			   ma.wAgentCode_Display
		FROM Rollsmary.dbo.mAgent ma 
		WHERE ma.wAgentCodeIn = @pAgentCodeIn
	END
END
GO
