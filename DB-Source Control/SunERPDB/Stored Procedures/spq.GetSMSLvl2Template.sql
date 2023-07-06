SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSMSLvl2Template]
(
    @pTemplateType  VARCHAR(50),
    @pRecipientType INT,         -- -1 = all
    @pLang          VARCHAR(10), -- '' = all
    @pPageSize      INT = 20,
    @pPageNum       INT = 1
)
AS
BEGIN
    SET NOCOUNT ON;

	/*
	BEGIN -- For Testing ONLY
	    EXEC spq.GetSMSLvl2Template_Test @pTemplateType = @pTemplateType,
	                                     @pRecipientType = @pRecipientType,
	                                     @pLang = @pLang,
	                                     @pPageSize = @pPageSize,
	                                     @pPageNum = @pPageNum

		RETURN;
	END;
	*/

    WITH cteData AS
    (
        SELECT d.RowID,
               d.wSMSLex2ID,
               d.wTemplateType,
               d.wLang,
               d.wRecipientType,
               d.wTemplateName,
               d.wPreCondition,
               d.wIfCondition,
               d.wIfTrueTemplateValue,
               d.wIfFalseTemplateValue,
               d.wL2FunctionCall,
               d.wL3FormatCode,
               d.wPostPrependText,
               d.wPostAppendText,
               d.wRemarks,
               d.wIfTrueTemplateFunctionCall,
               d.wIfFalseTemplateFunctionCall,
               d.wFinalTemplateFunctionCall
        FROM dbo.SMSLexL2 AS d
        WHERE (
                  d.wTemplateType = @pTemplateType
                  OR @pTemplateType = ''
                  OR d.wTemplateType = 'GLOBAL'
              )
              AND
              (
                  d.wRecipientType = @pRecipientType
                  OR @pRecipientType = -1
              )
              AND
              (
                  d.wLang = @pLang
                  OR @pLang = ''
              )
    ),
         cteExtraData AS
    (
        SELECT d.RowID,
               d.wSMSLex2ID,
               d.wTemplateType,
               d.wLang,
               d.wRecipientType,
               d.wTemplateName,
               d.wPreCondition,
               d.wIfCondition,
               d.wIfTrueTemplateValue,
               d.wIfFalseTemplateValue,
               d.wL2FunctionCall,
               d.wL3FormatCode,
               d.wPostPrependText,
               d.wPostAppendText,
               d.wRemarks,
               d.wIfTrueTemplateFunctionCall,
               d.wIfFalseTemplateFunctionCall,
               d.wFinalTemplateFunctionCall
        FROM dbo.SMSLexL2 AS d
        WHERE (
                  d.wTemplateType = @pTemplateType
                  OR @pTemplateType = ''
                  OR d.wTemplateType = 'GLOBAL'
              )
              AND
              (
                  d.wRecipientType = @pRecipientType
                  OR @pRecipientType = -1
              )
              AND (d.wLang = 'zh-TW')
              AND d.wTemplateName NOT IN
                  (
                      SELECT cteData.wTemplateType FROM cteData
                  )
    )
    SELECT *
    FROM cteData AS cd
    UNION
    SELECT *
    FROM cteExtraData AS ed
    ORDER BY cd.wTemplateType,
             cd.wRecipientType,
             cd.wLang OFFSET @pPageSize * (@pPageNum - 1) ROWS FETCH NEXT @pPageSize ROWS ONLY;
END;
GO
