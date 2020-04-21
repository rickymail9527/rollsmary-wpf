SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDV4CorpEventLst]
(@pAgentCodeIn AS VARCHAR(14))
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP 10
           ece.wStartDt,
           ece.wName,
           lu.wTitle AS wCategoryCName
    FROM CRM.dbo.eCorpEvent AS ece
    LEFT JOIN CRM.dbo.eCorpEventAgent AS ecea
        ON ecea.wCorpEventRid = ece.RowID
    LEFT JOIN CRM.dbo.mLookUp AS lu
        ON ece.wCategory = lu.wCode
           AND lu.wType = 'PROGRAMME_TYPE'
           AND lu.wLangCd = 'zh-tw'
    WHERE ecea.wAgentCodeIn = @pAgentCodeIn
    ORDER BY ece.wStartDt DESC;
END;

GO
