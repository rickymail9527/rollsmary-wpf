SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetChangeUpdatedIIS]
-- Add the parameters for the stored procedure here
(@pLatestUpdateTime DATETIME2)
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

    -- Insert statements for procedure here
    WITH cteMasterComp
    AS (SELECT TOP 1
            mic.wCompNo
        FROM dbo.mIISComp mic WITH (NOLOCK)
            INNER JOIN dbo.mIIS mi
                ON (
                       mi.RowID = mic.wRefRID
                       AND mi.wMaster = 'Y'
                       AND mi.wSlave = 'N'
                       AND mi.wStatus = 'A'
                   )
        WHERE mic.wStatus = 'A'),
         cteUpdatedIIS
    AS (SELECT mi.wAddress,
               mi.wIsOnline
        FROM dbo.mIIS mi WITH (NOLOCK)
        WHERE mi.wStatus = 'A'
              AND mi.wMaster = 'N'
              AND mi.wSlave = 'Y'
              AND mi.wLastCheckDateTime > @pLatestUpdateTime)
    SELECT ci.wAddress,
           ci.wIsOnline,
           cm.wCompNo
    FROM cteUpdatedIIS ci
        INNER JOIN cteMasterComp cm
            ON 1 = 1;
END;
GO
