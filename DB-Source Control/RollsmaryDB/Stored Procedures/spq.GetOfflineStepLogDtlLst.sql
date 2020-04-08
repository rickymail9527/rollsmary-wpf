SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOfflineStepLogDtlLst]
    @pStatus CHAR(1),
    @pLangCd VARCHAR(10),
    @pPageNum INT = 1,
    @pPageSize INT = 999
AS
BEGIN
    SET NOCOUNT ON;

    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

	SET @pStatus = ISNULL(@pStatus, '');

    WITH cteData
    AS (SELECT osld_t.RowID,
               osld_t.wOfflineStepLogRID,
               osld_t.wStatus,
               osld_t.wStartDateTime,
               osld_t.wEndDateTime,
               osld_t.wRemark,
               osld_t.wUpdDt,
               'N' AS RecordState
        FROM dbo.eOfflineStepLogDtl osld_t
        WHERE @pStatus = ''
              OR osld_t.wStatus = @pStatus),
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
