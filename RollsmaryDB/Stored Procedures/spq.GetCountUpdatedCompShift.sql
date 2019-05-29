SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCountUpdatedCompShift] (@pLatestUpdateTime DATETIME2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @sUseArch VARCHAR(1);
    SELECT @sUseArch = dbo.fnGetUseArch(@pLatestUpdateTime);
    WITH cteAllCompShift
    AS (SELECT RowID,
               wCompNo,
               wDate,
               wUpdDt,
               wShift,
               wUpdBy
        FROM dbo.eCompShift AS ect WITH (NOLOCK)
        UNION ALL
        SELECT RowID,
               wCompNo,
               wDate,
               wUpdDt,
               wShift,
               wUpdBy
        FROM arch.vwCompShift AS vct WITH (NOLOCK)
        WHERE @sUseArch = 'Y')
    SELECT COUNT(*) AS wCount,
           cs.wCompNo,
           cs.wDate AS wShiftDate,
           cs.wShift,
           MAX(cs.wUpdDt) AS wUpdDt,
           MAX(u.wCName) AS wUpdByName
    FROM cteAllCompShift cs
        LEFT JOIN mUsr u WITH (NOLOCK)
            ON cs.wUpdBy = u.RowID
    WHERE cs.wUpdDt > @pLatestUpdateTime
    GROUP BY cs.wCompNo,
             cs.wDate,
             cs.wShift;
END;
GO
