SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[FinApp_CheckResetAgentPasswordStatus]
(
/*
	Remark: 1.8.22 Set Request Id 需要一次性密碼認證請求 – 重置密碼 (sysFunction = BO_RESET_AGENT_PW)

	EXEC [apiGet].[Finance_CheckTempAgentPasswordStatus] '1000010053', '852' , '29293399' , 0 , 'e'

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

		IF ISNULL(@pDialCode,'') = '' OR ISNULL(@pTel,'') = '' 		
		BEGIN
			SET @pErrCode = 1000;
			SET @pErrMsg = 'ERR_REQUIRED_ATTR_MISSING';
			RAISERROR(@pErrMsg,16,1);
		END
		IF NOT EXISTS (SELECT TOP(1) 1 FROM [Rollsmary].[dbo].[eUsrSMSTel] eUST 
					WHERE eUST.wDialCode = @pDialCode AND eUST.wTel = @pTel AND
					eUST.wStatus = 'A' AND eUST.wSMSGrp = 'TEL_GRP_APP')
		BEGIN
			SET @pErrCode = 4004;
			SET @pErrMsg = 'ERR_RECORD_NOT_MATCH';
			RAISERROR(@pErrMsg,16,1);
		END
        IF NOT EXISTS (SELECT TOP(1) 1 FROM [Rollsmary].[dbo].[eUsrSMSTel] eUST 
					WHERE eUST.wAgentCodeIn = @pAgentCodeIn AND eUST.wDialCode = @pDialCode AND eUST.wTel = @pTel AND
					eUST.wStatus = 'A' AND eUST.wSMSGrp = 'TEL_GRP_APP')
		BEGIN
			SET @pErrCode = 4004;
			SET @pErrMsg = 'ERR_RECORD_NOT_MATCH';
			RAISERROR(@pErrMsg,16,1);
		END	
		IF NOT EXISTS (SELECT TOP(1) 1 FROM SUNERP.dbo.FinAppLoginInfo ali 
					WHERE ali.DialCode = @pDialCode AND ali.Tel = @pTel AND
					ali.IsActive = 'Y')
		BEGIN
			SET @pErrCode = 4004;
			SET @pErrMsg = 'ERR_RECORD_NOT_MATCH';
			RAISERROR(@pErrMsg,16,1);
		END	
		
		SELECT ali.DialCode, 
               ali.Tel
		FROM SUNERP.dbo.FinAppLoginInfo ali 
		WHERE ali.DialCode = @pDialCode AND ali.Tel = @pTel AND ali.SysStatus = 'A'
	END
END


GO
