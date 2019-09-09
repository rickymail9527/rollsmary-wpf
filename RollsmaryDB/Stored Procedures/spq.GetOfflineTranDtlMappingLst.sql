SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOfflineTranDtlMappingLst]
(
    @pTranRID BIGINT,
    @pCompNo INT,
    @pIsSync CHAR(1), -- Y: Sync use; N: General use
    @pOfflineRID BIGINT,
    @pMappingStr VARCHAR(50),
    @pOnlineRID BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    SET @pTranRID = ISNULL(@pTranRID, 0);
    SET @pCompNo = ISNULL(@pCompNo, 0);
    SET @pIsSync = ISNULL(@pIsSync, 'Y');
    SET @pOfflineRID = ISNULL(@pOfflineRID, 0);
    SET @pMappingStr = ISNULL(@pMappingStr, '');
    SET @pOnlineRID = ISNULL(@pOnlineRID, 0);

    WITH cteData
    AS (SELECT otdm_t.RowID,
               otdm_t.wHeadTranDtlRID,
			   otdm_t.wTailTranDtlRID,
               otdm_t.wTableName,
               otdm_t.wOfflineRID,
               otdm_t.wMappingStr,
               otdm_t.wOnlineRID,
               otdm_t.wIsDeleted,
               'N' AS RecordState
        FROM dbo.eOfflineTranDtlMapping otdm_t
            INNER JOIN dbo.eOfflineTranDtl eotd
                ON eotd.RowID = otdm_t.wHeadTranDtlRID
                   AND eotd.wStatus = 'O'
            INNER JOIN dbo.eOfflineTran eot
                ON eot.RowID = eotd.wTranRID
                   AND eot.wStatus = 'O'
        WHERE (
                  @pIsSync = 'N'
                  OR eot.RowID > @pTranRID
              )
              AND
              (
                  @pCompNo = 0
                  OR eot.wCompNo = @pCompNo
              )
              AND
              (
                  @pOfflineRID = 0
                  OR otdm_t.wOfflineRID = @pOfflineRID
              )
              AND
              (
                  @pMappingStr = ''
                  OR otdm_t.wMappingStr = @pMappingStr
              )
              AND
              (
                  @pOnlineRID = 0
                  OR otdm_t.wOnlineRID = @pOnlineRID
              )),
         cteCount
    AS (SELECT wRecordCount = COUNT(*)
        FROM cteData)
    SELECT d.*,
           c.wRecordCount
    FROM cteData d,
         cteCount c
    ORDER BY d.RowID;
END;
GO
