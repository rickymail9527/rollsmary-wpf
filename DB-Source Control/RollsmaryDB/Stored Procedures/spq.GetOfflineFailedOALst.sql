SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetOfflineFailedOALst]
    @pStatus CHAR(1),
    @pPageNum INT = 1,
    @pPageSize INT = 999
AS
BEGIN
    SET NOCOUNT ON;

    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    WITH cteData
    AS (SELECT ofoa_t.RowID,
               ofoa_t.wOARefNo,
               ofoa_t.wCompNo,
               ofoa_t.wCageCodeIn,
               ofoa_t.wTranType,
               ofoa_t.wIOUType,
               ofoa_t.wDate,
               ofoa_t.wCurDateTime,
               ofoa_t.wShift,
               ofoa_t.wRefNo,
               ofoa_t.wCurrCode,
               ofoa_t.wAmount,
               ofoa_t.wPenaltyRtnAmount,
               ofoa_t.wReturnType,
               ofoa_t.wPeriodCodeIn,
               ofoa_t.wStatus,
               ofoa_t.wRollSource,
               ofoa_t.wUpdBy,
               ofoa_t.wUpdDt,
               ofoa_t.wBatchID,
               'N' AS RecordState
        FROM dbo.eOfflineFailedOA ofoa_t
        WHERE @pStatus = ' '
              OR ofoa_t.wStatus = @pStatus),
         cteCount
    AS (SELECT wRecordCount = COUNT(*)
        FROM cteData)
    SELECT d.*,
           c.wRecordCount
    FROM cteData d,
         cteCount c
    ORDER BY d.wUpdDt DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS FETCH NEXT @pPageSize ROWS ONLY
    OPTION (RECOMPILE);
END;
GO
