SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDV4CreditDocLst]
(@pAgentCodeIn AS VARCHAR(14))
AS
BEGIN

    SET NOCOUNT ON;

    SELECT ed.wType,
           STUFF(
           (
               SELECT CHAR(10) + re.wDesc
               FROM RollsMary_Doc.dbo.eDocument AS re
               WHERE re.wType = ed.wType
                     AND re.wRefRID = ed.wRefRID
               FOR XML PATH('')
           ),
           1,
           1,
           ''
                ) AS wDesc,
           COUNT(1) AS wCnt
    FROM RollsMary_Doc.dbo.eDocument AS ed WITH (NOLOCK)
    WHERE ed.wType IN ( 'CC_DOC', 'ASSET', 'CONTRACT', 'RECORD' )
          AND ed.wSizeType = 'O'
          AND ed.wCategory = 'AGENT'
          AND ed.wRefRID = @pAgentCodeIn
    GROUP BY ed.wRefRID,
             ed.wType;
END;

GO
