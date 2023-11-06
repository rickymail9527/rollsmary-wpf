SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptMDV4ForeignTourLst]
(@pAgentCodeIn AS VARCHAR(14))
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP 10
           ft.wStartDate,
           l.wTitle AS wGameSiteCName,
           CASE ft.wTourType WHEN 'LOCAL' THEN N'本地團' WHEN 'FOREIGN' THEN N'外來團' ELSE N'' END AS wTourTypeCName,
		   SUM(ISNULL(mftd.wCapitalAmt, 0)) AS wCapitalAmt
    FROM dbo.mForeignTour AS ft
	LEFT JOIN dbo.mForeignTourDtl AS mftd ON mftd.wForeignTourRID = ft.RowID
    LEFT JOIN dbo.mLookUp AS l
        ON ft.wGameSite = l.wCode
           AND l.wType = 'F_GAMESITE'
    WHERE ft.wStatus = 'O'
          AND ft.wAgentCodeIn = @pAgentCodeIn
	GROUP BY CASE ft.wTourType WHEN 'LOCAL' THEN N'本地團' WHEN 'FOREIGN' THEN N'外來團' ELSE N'' END,
             ft.wStartDate,
             l.wTitle
    ORDER BY ft.wStartDate DESC;
END;

GO
