SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOpenTranRequestDtl] @pRowID BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    SELECT otrd_t.RowID,
           otrd_t.wRequestRid,
           otrd_t.wToAgentCodeIn,
           otrd_t.wAction,
           otrd_t.wAmount,
           otrd_t.wUpdBy,
           otrd_t.wUpdDt,
           'N' AS RecordState
    FROM dbo.eOpenTranRequestDtl otrd_t
    WHERE @pRowID = otrd_t.RowID;
END;
GO
