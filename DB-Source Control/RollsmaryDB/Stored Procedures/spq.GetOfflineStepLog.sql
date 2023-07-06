SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOfflineStepLog] @pRowID BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    SELECT osl_t.RowID,
           osl_t.wOfflineStepRID,
           osl_t.wTranRID,
           osl_t.wCompNo,
           osl_t.wStatus,
           osl_t.wParams,
           osl_t.wUpdDt,
           'N' AS RecordState
    FROM dbo.eOfflineStepLog osl_t
    WHERE @pRowID = osl_t.RowID;
END;
GO
