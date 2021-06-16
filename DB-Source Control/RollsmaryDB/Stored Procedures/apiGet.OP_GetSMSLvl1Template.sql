SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[OP_GetSMSLvl1Template] (
	/*
	版面:	營運管理Dtl,  營運每日訊息表
	Remark: ①營運管理Dtl-> Save時Send SMS時找到SMS Template的信息 ②營運每日訊息表->生成提示短訊時 找到SMS Template的信息
	
	EXEC [apiGet].[OP_GetSMSLvl1Template] 'SMS_OPERATE_OPEN', 3,  'zh-TW', 2000, 1
	EXEC [apiGet].[OP_GetSMSLvl1Template] 'SMS_OPERATE_OPEN', -1,  '', 2000, 1
	*/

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
		FROM [dbo].[mSMSLexL1] d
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
		FROM [dbo].[mSMSLexL1] d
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
