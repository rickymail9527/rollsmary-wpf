SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCountUpdatedOperateTran_PLACE] (@pLatestUpdateTime DATETIME2)
AS
BEGIN
    SET NOCOUNT ON;

    WITH cteAllOperateTran
    AS (SELECT eot.RowID,
               eot.wUpdBy,
               eot.wUpdDt
        FROM dbo.eOperateTran AS eot WITH (NOLOCK)
    --   UNION ALL
    --   SELECT vot.RowID, vot.wUpdBy, vot.wUpdDt FROM arch.vwOperateTran AS vot
    ),
         cteAllOperateTranDtl
    AS (SELECT eotd.wGameSite,
               eotd.wOperateTranRID,
               eotd.wStatusOperate,
               eotd.wStatusPlace
        FROM dbo.eOperateTranDtl AS eotd WITH (NOLOCK)
         --   UNION ALL
         --   SELECT votd.wGameSite, votd.wOperateTranRID, votd.wStatusOperate, votd.wStatusPlace FROM arch.vwOperateTranDtl AS votd
         )
    SELECT COUNT(*) AS wCount,
           otd.wGameSite AS wCompNo,
		   MAX(ot.wUpdDt) AS wUpdDt,
           MAX(u.wCName) AS wUpdByName
    FROM cteAllOperateTran ot
        INNER JOIN cteAllOperateTranDtl otd
            ON ot.RowID = otd.wOperateTranRID
        LEFT JOIN dbo.mCompany comp WITH (NOLOCK)
            ON otd.wGameSite = comp.wCompNo
               AND comp.wStatus = 'A'
               AND comp.wHaveStaff = 1
        LEFT JOIN dbo.mUsr u WITH (NOLOCK)
            ON ot.wUpdBy = u.RowID
    WHERE otd.wStatusOperate NOT IN ( '1', '6', '9' )
          AND otd.wStatusPlace = 1
          AND comp.wHaveStaff > 0
          AND ot.wUpdDt > @pLatestUpdateTime
    GROUP BY otd.wGameSite;
END;


GO
