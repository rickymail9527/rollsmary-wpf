SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSMSLvl3Template] (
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
			wSMSLex3Id,
			wTemplateType,
			wLang,
			wRecipientType,
			wTemplateName,
			wTemplateDesc,
			wValue
		FROM [dbo].[mSMSLexL3] d
		WHERE (
				d.wTemplateType = @pTemplateType
				OR @pTemplateType = ''
				OR d.wTemplateType = 'GLOBAL'
				)
			AND (
				d.wRecipientType = @pRecipientType
				OR @pRecipientType = - 1
				OR wRecipientType = 1
				)
			AND (
				d.wLang = @pLang
				OR @pLang = ''
				)
		),
	cteExtraData
	AS (
		SELECT RowID,
			wSMSLex3Id,
			wTemplateType,
			wLang,
			wRecipientType,
			wTemplateName,
			wTemplateDesc,
			wValue
		FROM [dbo].[mSMSLexL3] d
		WHERE (
				d.wTemplateType = @pTemplateType
				OR @pTemplateType = ''
				OR d.wTemplateType = 'GLOBAL'
				)
			AND (
				d.wRecipientType = @pRecipientType
				OR @pRecipientType = - 1
				OR wRecipientType = 1
				)
			AND (d.wLang = 'zh-TW')
			AND d.wTemplateName NOT IN (
				SELECT cd.wTemplateName
				FROM cteData cd
				)
		)
	SELECT *
	INTO #tmpResult
	FROM cteData cd
	UNION
	SELECT *
	FROM cteExtraData ed
	


	IF @pTemplateType <> 'SMS_EXPDAILY_COMPLEX' BEGIN
		SELECT * FROM #tmpResult
		ORDER BY wTemplateType,
				wRecipientType,
				wLang OFFSET @pPageSize * (@pPageNum - 1) ROWS
		FETCH NEXT @pPageSize ROWS ONLY
	END ELSE
	BEGIN
		SELECT * FROM #tmpResult
		ORDER BY wTemplateType desc,
				wRecipientType,
				wLang OFFSET @pPageSize * (@pPageNum - 1) ROWS
		FETCH NEXT @pPageSize ROWS ONLY
	end

	
END
GO
