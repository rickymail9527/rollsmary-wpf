SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSMSLvl3Template]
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
	    EXEC spq.GetSMSLvl3Template_Test @pTemplateType = @pTemplateType,
	                                     @pRecipientType = @pRecipientType,
	                                     @pLang = @pLang,
	                                     @pPageSize = @pPageSize,
	                                     @pPageNum = @pPageNum

		RETURN;
	END;
	*/

    /*
    DECLARE @sRtn TABLE
    (
        RowID         BIGINT NOT NULL,
        wSMSLex3ID     INT,
        wTemplateType  VARCHAR(50),
        wLang          VARCHAR(10),
        wRecipientType INT,
        wTemplateName  NVARCHAR(40),
        wTemplateDesc  NVARCHAR(100),
        wValue         NVARCHAR(3000)
    );
	SELECT * FROM @sRtn AS sr; 
	RETURN;
	--*/

    WITH cteData AS
    (
        SELECT d.RowID,
               d.wSMSLex3Id,
               d.wTemplateType,
               d.wLang,
               d.wRecipientType,
               d.wTemplateName,
               d.wTemplateDesc,
               d.wValue
        FROM dbo.SMSLexL3 AS d
        WHERE (
                  d.wTemplateType = @pTemplateType
                  OR @pTemplateType = ''
                  OR d.wTemplateType = 'GLOBAL'
              )
              AND
              (
                  d.wRecipientType = @pRecipientType
                  OR @pRecipientType = -1
                  OR d.wRecipientType = 1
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
               d.wSMSLex3Id,
               d.wTemplateType,
               d.wLang,
               d.wRecipientType,
               d.wTemplateName,
               d.wTemplateDesc,
               d.wValue
        FROM dbo.SMSLexL3 AS d
        WHERE (
                  d.wTemplateType = @pTemplateType
                  OR @pTemplateType = ''
                  OR d.wTemplateType = 'GLOBAL'
              )
              AND
              (
                  d.wRecipientType = @pRecipientType
                  OR @pRecipientType = -1
                  OR d.wRecipientType = 1
              )
              AND (d.wLang = 'zh-TW')
              AND d.wTemplateName NOT IN
                  (
                      SELECT cd.wTemplateName FROM cteData AS cd
                  )
    )
    SELECT *
    INTO #tmpResult
    FROM cteData AS cd
    UNION
    SELECT *
    FROM cteExtraData AS ed;



    IF @pTemplateType <> 'SMS_EXPDAILY_COMPLEX'
    BEGIN
        SELECT *
        FROM #tmpResult
        ORDER BY wTemplateType,
                 wRecipientType,
                 wLang OFFSET @pPageSize * (@pPageNum - 1) ROWS FETCH NEXT @pPageSize ROWS ONLY;
    END;
    ELSE
    BEGIN
        SELECT *
        FROM #tmpResult
        ORDER BY wTemplateType DESC,
                 wRecipientType,
                 wLang OFFSET @pPageSize * (@pPageNum - 1) ROWS FETCH NEXT @pPageSize ROWS ONLY;
    END;


END;
GO
