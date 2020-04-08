SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOfflineStepLogLst]
    @pCompNo INT,
    @pStatus CHAR(1)
AS
BEGIN
    SET NOCOUNT ON;

    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    SET @pCompNo = ISNULL(@pCompNo, 0);
    SET @pStatus = ISNULL(@pStatus, '');

    WITH cteData
    AS (SELECT osl_t.RowID,
               osl_t.wOfflineStepRID,
               mos.wStepCode,
               mos.wStepDesc,
               osl_t.wTranRID,
               osl_t.wCompNo,
               osl_t.wStatus,
               osl_t.wParams,
               osl_t.wUpdDt,
			   eosld.RowID AS wDtlRID,
               eosld.wStartDateTime,
               eosld.wEndDateTime,
               eosld.wRemark,
               'N' AS RecordState
        FROM dbo.eOfflineStepLog osl_t
            INNER JOIN dbo.mOfflineStep mos
                ON mos.RowID = osl_t.wOfflineStepRID
			INNER JOIN dbo.eOfflineStepLogDtl eosld ON eosld.wOfflineStepLogRID = osl_t.RowID
        WHERE (
                  @pCompNo = 0
                  OR osl_t.wCompNo = @pCompNo
              )
              AND
              (
                  @pStatus = ''
                  OR osl_t.wStatus = @pStatus
              )),
         cteCount
    AS (SELECT wRecordCount = COUNT(*)
        FROM cteData)
    SELECT d.*,
           c.wRecordCount
    FROM cteData d,
         cteCount c
    ORDER BY d.wUpdDt DESC;
END;
GO
