SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOfflineStepLst]
AS
BEGIN
    SET NOCOUNT ON;

    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    WITH cteData
    AS (SELECT os_t.RowID,
               os_t.wStepCode,
               os_t.wStepDesc,
               'N' AS RecordState
        FROM dbo.mOfflineStep os_t),
         cteCount
    AS (SELECT wRecordCount = COUNT(*)
        FROM cteData)
    SELECT d.*,
           c.wRecordCount
    FROM cteData d,
         cteCount c;
END;
GO
