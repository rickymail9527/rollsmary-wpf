SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOpenTranRequestDtlLst]
    @pRequestRid BIGINT,
    @pPageNum INT = 1,
    @pPageSize INT = 999
AS
BEGIN
    SET NOCOUNT ON;

    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    SET @pRequestRid = ISNULL(@pRequestRid, 0);

    WITH cteData
    AS (SELECT otrd_t.RowID,
               otrd_t.wRequestRid,
               otrd_t.wToAgentCodeIn AS wAgentCodeIn,
               otrd_t.wAction,
               otrd_t.wAmount,
               otrd_t.wUpdBy,
               otrd_t.wUpdDt,
			   ma.wAgentCode_Display,
			   ma.wAgentCode,
			   ma.wCName,
               'N' AS RecordState
        FROM dbo.eOpenTranRequestDtl otrd_t
		LEFT JOIN dbo.mAgent ma WITH (NOLOCK) ON ma.wAgentCodeIn = otrd_t.wToAgentCodeIn
        WHERE @pRequestRid = 0
              OR otrd_t.wRequestRid = @pRequestRid),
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
