SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetOpenTranRequestLst]
    @pAgentCodeIn VARCHAR(14),
    @pCompNo INT,
    @pCurDateTimeFrom DATETIME2,
    @pCurDateTimeTo DATETIME2,
    @pAction VARCHAR(20),
    @pStatus CHAR(1),
    @pPageNum INT = 1,
    @pPageSize INT = 999
AS
BEGIN
    SET NOCOUNT ON;

    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
    SET @pCompNo = ISNULL(@pCompNo, 0);
    SET @pCurDateTimeFrom = ISNULL(@pCurDateTimeFrom, CAST('0001-01-01 00:00:00.0000' AS DATETIME2));
    SET @pCurDateTimeTo = ISNULL(@pCurDateTimeTo, CAST('9999-12-31 23:59:59.9999' AS DATETIME2));
    SET @pAction = ISNULL(@pAction, '');
    SET @pStatus = ISNULL(@pStatus, '');

    WITH cteData
    AS (SELECT otr_t.RowID,
               otr_t.wCompNo,
               otr_t.wCageCodeIn,
               otr_t.wCurDateTime,
               otr_t.wTranType,
               otr_t.wAgentCodeIn,
               otr_t.wCustomerRid,
               otr_t.wMDUsrRid,
               otr_t.wStatus,
               otr_t.wRemark,
               otr_t.wSysRemark,
               otr_t.wCurrCode,
               otr_t.wAmount,
               otr_t.wAction,
               otr_t.wOperator,
               otr_t.wShowType,
               otr_t.wIsRead,
               otr_t.wIsIVR,
               otr_t.wIVRAuthBy,
               otr_t.wIVRAuthDt,
               otr_t.wCageAuthBy,
               otr_t.wGUID,
               otr_t.wUpdBy,
               otr_t.wUpdDt,
			   ma.wAgentCode_Display,
			   ISNULL(mc.wCustCName, '') AS wCustName,
			   ISNULL(mdu.wCName, '') AS wMDUsrByCName,
			   ISNULL(upu.wCName, '') AS wUpdByCName,
               'N' AS RecordState,
			   otr_t.wCageUpdBy,
			   otr_t.wCageUpdDt
        FROM dbo.eOpenTranRequest otr_t
		LEFT JOIN dbo.mAgent ma WITH (NOLOCK) ON ma.wAgentCodeIn = otr_t.wAgentCodeIn
		LEFT JOIN dbo.mCustomer mc WITH (NOLOCK) ON mc.RowID = otr_t.wCustomerRid
		LEFT JOIN dbo.mUsr mdu WITH (NOLOCK) ON mdu.RowID = otr_t.wMDUsrRid
		LEFT JOIN dbo.mUsr upu WITH (NOLOCK) ON upu.RowID = otr_t.wUpdBy
        WHERE (
                  @pAgentCodeIn = ''
                  OR otr_t.wAgentCodeIn = @pAgentCodeIn
              )
              AND
              (
                  @pCompNo = 0
                  OR otr_t.wCompNo = @pCompNo
              )
              AND (otr_t.wCurDateTime
              BETWEEN @pCurDateTimeFrom AND @pCurDateTimeTo
                  )
              AND
              (
                  @pAction = ''
                  OR otr_t.wAction = @pAction
              )
              AND
              (
                  @pStatus = ''
                  OR otr_t.wStatus = @pStatus
              )),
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
