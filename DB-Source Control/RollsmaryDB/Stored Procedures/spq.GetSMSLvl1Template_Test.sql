SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSMSLvl1Template_Test] (
	@pTemplateType VARCHAR(50),
	@pRecipientType INT, -- -1 = all
	@pLang VARCHAR(10), -- '' = all
	@pPageSize INT = 20,
	@pPageNum INT = 1
	)
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteData
	AS (
		SELECT RowID,
			wSMSLex1Id,
			wTemplateType,
			wLang,
			wRecipientType,
			wTemplateDesc,
			wTemplateValue
		FROM [dbo].[mSMSLexL1_Test] d
		WHERE (
				d.wTemplateType = @pTemplateType
				OR @pTemplateType = ''
				)
			AND (
				d.wRecipientType = @pRecipientType
				OR @pRecipientType = - 1
				)
			AND (
				d.wLang = @pLang
				OR @pLang = ''
				)
		),
	cteExtraData
	AS (
		SELECT RowID,
			wSMSLex1Id,
			wTemplateType,
			wLang,
			wRecipientType,
			wTemplateDesc,
			wTemplateValue
		FROM [dbo].[mSMSLexL1_Test] d
		WHERE (
				d.wTemplateType = @pTemplateType
				OR @pTemplateType = ''
				)
			AND (
				d.wRecipientType = @pRecipientType
				OR @pRecipientType = - 1
				)
			AND (d.wLang = 'zh-TW')
			AND d.wTemplateType NOT IN (
				SELECT cd.wTemplateType
				FROM cteData cd
				)
		)
	SELECT *
	FROM cteData cd
	UNION
	SELECT *
	FROM cteExtraData ed
	ORDER BY wTemplateType,
		wRecipientType,
		wLang OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
END
GO
