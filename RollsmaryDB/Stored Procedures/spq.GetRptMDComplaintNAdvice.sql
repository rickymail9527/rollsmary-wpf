SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptMDComplaintNAdvice]
    -- Add the parameters for the stored procedure here

	/*
		exec [spq].[GetRptMDComplaintNAdvice] 1000010180
		select * from magent
	*/
    @pAgentCodeIn VARCHAR(14)
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

    -- Insert statements for procedure here
    WITH cteData
    AS (SELECT 'COMPLAINT' AS wType,
               ec.wTranDt AS wDate,
               SUBSTRING(ec.wContent, 1, 45) + CASE
                                                   WHEN LEN(ec.wContent) > 30 THEN
                                                       '....'
                                                   ELSE
                                                       ''
                                               END AS wContent,
               mlu.wTitle AS wStatus,
               COUNT(1) OVER () AS wCnt
        FROM CRM.dbo.eComplaint ec
            LEFT JOIN CRM.dbo.mLookUp mlu
                ON mlu.wType = 'OTHER_COMPLAINT'
                   AND mlu.wLangCd = 'zh-tw'
                   AND mlu.wCode = ec.wComplaintStatus
        WHERE ec.wStatus = 'A'
              AND ec.wAgentCodeIn = @pAgentCodeIn
        UNION ALL
        SELECT 'ADVICE' AS wType,
               ea.wDate AS wDate,
               SUBSTRING(ea.wContent, 1, 45) + CASE
                                                   WHEN LEN(ea.wContent) > 30 THEN
                                                       '....'
                                                   ELSE
                                                       ''
                                               END AS wContent,
               mlu.wTitle AS wStatus,
               COUNT(1) OVER () AS wCnt
        FROM CRM.dbo.eAdvice ea
            LEFT JOIN CRM.dbo.mLookUp mlu
                ON mlu.wType = 'ADVICE_STATUS'
                   AND mlu.wLangCd = 'zh-tw'
                   AND mlu.wCode = ea.wAdviceStatus
        WHERE ea.wStatus = 'A'
              AND ea.wAgentCodeIn = @pAgentCodeIn)
    SELECT cd.wType,
           cd.wDate,
           REPLACE(REPLACE(cd.wContent, CHAR(13), ' '), CHAR(10), ' ') AS wContent,
           cd.wStatus,
           cd.wCnt
    FROM cteData cd
    ORDER BY cd.wType,
             cd.wDate desc;
END;

GO
