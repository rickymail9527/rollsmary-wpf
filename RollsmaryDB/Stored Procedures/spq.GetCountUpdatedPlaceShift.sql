SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCountUpdatedPlaceShift] (@pLatestUpdateTime DATETIME2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SELECT COUNT(*) AS wCount,
           ps.wCompNo,
           ps.wDate AS wShiftDate,
           MAX(ps.wUpdDt) AS wUpdDt,
           MAX(u.wCName) AS wUpdByName
    FROM ePlaceShift ps WITH (NOLOCK)
        LEFT JOIN mUsr u WITH (NOLOCK)
            ON ps.wUpdBy = u.RowID
    WHERE ps.wUpdDt > @pLatestUpdateTime
    GROUP BY ps.wCompNo,
             ps.wDate;
END;
GO
