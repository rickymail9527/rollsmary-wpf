SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetDistance]
(
    @pLongitude1  FLOAT,
    @pLatitude1   FLOAT,
    @pLongitude2  FLOAT,
    @pLatitude2   FLOAT
)
    RETURNS FLOAT
AS
BEGIN
    DECLARE @sEarthRadius FLOAT = 6378137.0; -- 地球半徑
    DECLARE @sPI FLOAT = PI();

    DECLARE @sResult FLOAT;

    IF @pLongitude1 IS NOT NULL AND @pLatitude1 IS NOT NULL AND @pLongitude2 IS NOT NULL AND @pLatitude2 IS NOT NULL
        SET @sResult = @sEarthRadius * ACOS( SIN(@pLatitude1 / 180 * @sPI) * SIN(@pLatitude2 / 180 * @sPI) + COS(@pLatitude1 / 180 * @sPI) * COS(@pLatitude2 / 180 * @sPI) * COS((@pLongitude1 - @pLongitude2) / 180 * @sPI))
   
    RETURN @sResult
END
GO
