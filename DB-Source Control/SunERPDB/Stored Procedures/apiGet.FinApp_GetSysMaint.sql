SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[FinApp_GetSysMaint]
(
	/*
		Finance App
		21.1 Get System Maintenance 系統維護-獲取維護詳情

		EXEC [apiGet].[FinApp_GetSysMaint] @pLangCd = 'zh-CN'
	*/
	@pLangCd        VARCHAR(10)
)
AS
BEGIN
	DECLARE @sIsMaintenance bit = 0
	DECLARE @sMessageText   nvarchar(4000) = N''

	IF @pLangCd IS NULL BEGIN
		SET @pLangCd = ''
	END
	
	SELECT 
		@sIsMaintenance = IsMaintenance,
		@sMessageText = ISNULL(ISNULL(TargetInfo.MessageText, CASE WHEN @pLangCd NOT IN ('zh-TW', 'zh-CN') THEN EngInfo.MessageText ELSE '' END), '')
	FROM [dbo].[FinAppSysMaint] fasm
	OUTER APPLY(
		SELECT TOP(1)
			MessageText
		FROM OPENJSON (fasm.DataJson)
		WITH(
			LanguageCd   varchar(10)     N'$.languageCd',
			MessageText  nvarchar(4000)  N'$.messageText'
		)
		WHERE LanguageCd = @pLangCd
	) TargetInfo
	OUTER APPLY(
		SELECT TOP(1)
			MessageText
		FROM OPENJSON (fasm.DataJson)
		WITH(
			LanguageCd   varchar(10)     N'$.languageCd',
			MessageText  nvarchar(4000)  N'$.messageText'
		)
		WHERE LanguageCd = 'en-US'
	) EngInfo

	SELECT 
		@sIsMaintenance AS IsMaintenance, 
		@sMessageText   AS MessageText
END
GO
