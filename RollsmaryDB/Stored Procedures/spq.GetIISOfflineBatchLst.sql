SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
For HQ only
*/
CREATE PROCEDURE [spq].[GetIISOfflineBatchLst]
AS
BEGIN

    SET NOCOUNT ON;

    ;WITH cteTranBatch
    AS (
       -- Suppose only one record
       SELECT TOP 1
              RowID,
              wOfflineDateTime,
              wStartSyncDateTime,
              wLastSyncDateTime
       FROM RollsMary.dbo.eOfflineTranBatch
       WHERE wStatus = 'O'
       ORDER BY wOfflineDateTime DESC),
          cteOfflineTran
    AS (SELECT eot.wCageCodeIn AS wCageCodeIn,
               COUNT(1) AS wOfflineWorkCount,
               MAX(ctb.RowID) AS wBatchID,
			   MAX(ctb.wOfflineDateTime) AS wOfflineDateTime,
               MAX(ctb.wStartSyncDateTime) AS wStartSyncDateTime,
               MAX(ctb.wLastSyncDateTime) AS wLastSyncDateTime
        FROM RollsMary.dbo.eOfflineTran eot
            INNER JOIN cteTranBatch ctb
                ON eot.wBatchID = ctb.RowID
        WHERE wStatus = 'O'
        GROUP BY wCageCodeIn)
    SELECT mi.RowID,
		   mi.wAddress,
           mi.wIsOnline,
           mi.wLastCheckDateTime,
           mi.wLastOfflineDateTime,
		   mic.wCompNo,
		   mic.wCageCodeIn,
           cteTB.wBatchID,
		   cteTB.wOfflineDateTime,
           cteTB.wOfflineWorkCount,
           cteTB.wStartSyncDateTime,
           cteTB.wLastSyncDateTime
    FROM RollsMary.dbo.mIIS mi
        INNER JOIN RollsMary.dbo.mIISComp mic
            ON (
                   mic.wRefRID = mi.RowID
                   AND mic.wStatus = 'A'
               )
        LEFT JOIN cteOfflineTran cteTB
            ON mic.wCageCodeIn = cteTB.wCageCodeIn
    WHERE mi.wStatus = 'A';
END;
GO
