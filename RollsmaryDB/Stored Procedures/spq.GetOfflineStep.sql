SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetOfflineStep] @pRowID BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    SELECT os_t.RowID,
           os_t.wStepCode,
           os_t.wStepDesc,
           'N' AS RecordState
    FROM dbo.mOfflineStep os_t
    WHERE @pRowID = os_t.RowID;
END;
GO
