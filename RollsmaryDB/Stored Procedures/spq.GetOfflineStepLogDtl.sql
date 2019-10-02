SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOfflineStepLogDtl] @pRowID BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    SELECT eosl.RowID,
           eosl.wOfflineStepRID,
           eosl.wTranRID,
           eosl.wCompNo,
           eosl.wStatus,
           eosl.wParams,
           eosl.wUpdDt,
           osld_t.wStartDateTime,
           osld_t.wEndDateTime,
           osld_t.wRemark,
           'N' AS RecordState
    FROM dbo.eOfflineStepLog eosl
	INNER JOIN dbo.eOfflineStepLogDtl osld_t ON osld_t.wOfflineStepLogRID = eosl.RowID
    WHERE @pRowID = osld_t.RowID;
END;
GO
