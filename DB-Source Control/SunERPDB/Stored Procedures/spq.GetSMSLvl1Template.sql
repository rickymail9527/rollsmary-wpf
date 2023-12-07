SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSMSLvl1Template]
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
	    EXEC spq.GetSMSLvl1Template_Test @pTemplateType = @pTemplateType,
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
               d.wSMSLex1Id,
               d.wTemplateType,
               d.wLang,
               d.wRecipientType,
               d.wTemplateDesc,
               d.wTemplateValue
        FROM dbo.SMSLexL1 AS d
        WHERE (
                  d.wTemplateType = @pTemplateType
                  OR @pTemplateType = ''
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
               d.wSMSLex1Id,
               d.wTemplateType,
               d.wLang,
               d.wRecipientType,
               d.wTemplateDesc,
               d.wTemplateValue
        FROM dbo.SMSLexL1 AS d
        WHERE (
                  d.wTemplateType = @pTemplateType
                  OR @pTemplateType = ''
              )
              AND
              (
                  d.wRecipientType = @pRecipientType
                  OR @pRecipientType = -1
              )
              AND (d.wLang = 'zh-TW')
              AND d.wTemplateType NOT IN
                  (
                      SELECT cd.wTemplateType FROM cteData AS cd
                  )
    )
    SELECT *
    FROM cteData AS cd
    UNION
    SELECT *
    FROM cteExtraData AS ed
    ORDER BY cd.wTemplateType,
             cd.wRecipientType,
             cd.wLang 
	OFFSET @pPageSize * (@pPageNum - 1) ROWS
	FETCH NEXT @pPageSize ROWS ONLY;
END;

GO
