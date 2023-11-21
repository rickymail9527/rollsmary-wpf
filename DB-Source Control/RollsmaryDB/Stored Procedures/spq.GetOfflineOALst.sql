SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetOfflineOALst]
    @pRowID BIGINT,
    @pStatus CHAR(1),
    @pOARefNo VARCHAR(30),
    @pRefNo VARCHAR(15),
    @pUpdDt DATETIME2,
    @pBatchID BIGINT,
    @pPageNum INT = 1,
    @pPageSize INT = 999
AS
BEGIN
    SET NOCOUNT ON;

    SET @pRowID = ISNULL(@pRowID, 0);
    SET @pStatus = ISNULL(@pStatus, '');
    SET @pOARefNo = ISNULL(@pOARefNo, '');
    SET @pRefNo = ISNULL(@pRefNo, '');
    SET @pBatchID = ISNULL(@pBatchID, 0);
    SET @pUpdDt = ISNULL(@pUpdDt, CAST('0001-01-01' AS DATETIME2));

    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    WITH cteData
    AS (SELECT oa.RowID,
               oa.wOARefNo,
               oa.wCompNo,
               oa.wCageCodeIn,
               mc.wCName AS wCageCName,
               oa.wTranType,
               oa.wIOUType,
               oa.wDate,
               oa.wCurDateTime,
               oa.wShift,
               oa.wRefNo,
               oa.wCurrCode,
               oa.wAmount,
               oa.wPenaltyRtnAmount,
               oa.wReturnType,
               oa.wPeriodCodeIn,
               oa.wStatus,
               oa.wRollSource,
               oa.wUpdBy,
               oa.wUpdDt,
               oa.wBatchID,
               mu.wCName AS wUpdByCName,
               eofo.wTranType AS wHQOATranType,
               eofo.wIOUType AS wHQOAIOUType,
               eofo.wCurrCode AS wHQOACurrCode,
               eofo.wAmount AS wHQOAAmount,
               eofo.wPenaltyRtnAmount AS wHQOAPenaltyRtnAmount,
               eofo.wReturnType AS wHQOAReturnType,
               eofo.wRollSource AS wHQOARollSource
        FROM dbo.eOfflineOA oa
            INNER JOIN RollsMary.dbo.mCage mc
                ON mc.wCageCodeIn = oa.wCageCodeIn
            INNER JOIN RollsMary.dbo.mUsr mu
                ON mu.RowID = oa.wUpdBy
			LEFT JOIN dbo.eOfflineFailedOA eofo
				ON eofo.RowID = oa.RowID
        WHERE (
                  @pStatus = ''
                  OR oa.wStatus = @pStatus
              )
              AND
              (
                  @pRowID = 0
                  OR oa.RowID > @pRowID
              )
              AND
              (
                  @pOARefNo = ''
                  OR oa.wOARefNo = @pOARefNo
              )
              AND
              (
                  @pRefNo = ''
                  OR oa.wRefNo = @pRefNo
              )
              AND
              (
                  @pBatchID = 0
                  OR oa.wBatchID = @pBatchID
              )
              AND (oa.wUpdDt > @pUpdDt)),
         cteCount
    AS (SELECT wRecordCount = COUNT(*)
        FROM cteData)
    SELECT d.*,
           c.wRecordCount
    FROM cteData d,
         cteCount c
    ORDER BY d.RowID DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS FETCH NEXT @pPageSize ROWS ONLY
    OPTION (RECOMPILE);

END;
GO
