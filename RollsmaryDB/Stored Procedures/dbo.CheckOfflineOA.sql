SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[CheckOfflineOA]
(
    @pLastOfflineDateTime DATETIME2,
    @pCompNo INT,
    @pMainCompNo INT,
    @pErrCode INT OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;

	-- Same result set to SetOfflineOA
    --  result set
    --DECLARE @sReturn TABLE
    --(
    --    RowID BIGINT,
    --    wOARefNo VARCHAR(15),
    --    wCompNo INT,
    --    wCageCodeIn VARCHAR(14),
    --    wTranType VARCHAR(5),
    --    wIOUType VARCHAR(10),
    --    wDate DATE,
    --    wCurDateTime DATETIME2(7),
    --    wShift CHAR(1),
    --    wRefNo VARCHAR(15),
    --    wCurrCode VARCHAR(3),
    --    wAmount NUMERIC(18, 4),
    --    wPenaltyRtnAmount NUMERIC(18, 4),
    --    wReturnType VARCHAR(10),
    --    wPeriodCodeIn VARCHAR(14),
    --    wStatus CHAR(1),
    --    wRollSource VARCHAR(15),
    --    wUpdBy BIGINT,
    --    wUpdDt DATETIME2(7),
    --    wBatchID BIGINT
    --);
    --SELECT *
    --FROM @sReturn;
    --RETURN;
    --  end result 

    CREATE TABLE #sDataSet_OfflineOAData
    (
        RowID BIGINT,
        wOARefNo VARCHAR(15),
        wCompNo INT,
        wCageCodeIn VARCHAR(14),
        wTranType VARCHAR(5),
        wIOUType VARCHAR(10),
        wDate DATE,
        wCurDateTime DATETIME2(7),
        wShift CHAR(1),
        wRefNo VARCHAR(15),
        wCurrCode VARCHAR(3),
        wAmount NUMERIC(18, 4),
        wPenaltyRtnAmount NUMERIC(18, 4),
        wReturnType VARCHAR(10),
        wPeriodCodeIn VARCHAR(14),
        wStatus CHAR(1),
        wRollSource VARCHAR(15),
        wUpdBy BIGINT,
        wUpdDt DATETIME2(7),
        wBatchID BIGINT
    );

    CREATE TABLE #sDataSet_IOUTranOAData
    (
        RowID BIGINT,
        wOARefNo VARCHAR(15),
        wCompNo INT,
        wCageCodeIn VARCHAR(14),
        wTranType VARCHAR(5),
        wIOUType VARCHAR(10),
        wDate DATE,
        wCurDateTime DATETIME2(7),
        wShift CHAR(1),
        wRefNo VARCHAR(15),
        wCurrCode VARCHAR(3),
        wAmount NUMERIC(18, 4),
        wPenaltyRtnAmount NUMERIC(18, 4),
        wReturnType VARCHAR(10),
        wPeriodCodeIn VARCHAR(14),
        wStatus CHAR(1),
        wRollSource VARCHAR(15),
        wUpdBy BIGINT,
        wUpdDt DATETIME2(7),
        wBatchID BIGINT
    );

    DECLARE @sIsError CHAR(1) = 'N';

    SET @pErrMsg = ISNULL(@pErrMsg, '');

    INSERT INTO #sDataSet_OfflineOAData
    (
        RowID,
        wOARefNo,
        wCompNo,
        wCageCodeIn,
        wTranType,
        wIOUType,
        wDate,
        wCurDateTime,
        wShift,
        wRefNo,
        wCurrCode,
        wAmount,
        wPenaltyRtnAmount,
        wReturnType,
        wPeriodCodeIn,
        wStatus,
        wRollSource,
        wUpdBy,
        wUpdDt,
        wBatchID
    )
    SELECT oa.RowID,
           oa.wOARefNo,
           oa.wCompNo,
           oa.wCageCodeIn,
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
           oa.wBatchID
    FROM dbo.eOfflineOA oa
    WHERE oa.wCurDateTime >= @pLastOfflineDateTime
          AND oa.wCompNo = @pCompNo;

    INSERT INTO #sDataSet_IOUTranOAData
    (
        RowID,
        wOARefNo,
        wCompNo,
        wCageCodeIn,
        wTranType,
        wIOUType,
        wDate,
        wCurDateTime,
        wShift,
        wRefNo,
        wCurrCode,
        wAmount,
        wPenaltyRtnAmount,
        wReturnType,
        wPeriodCodeIn,
        wStatus,
        wRollSource,
        wUpdBy,
        wUpdDt,
        wBatchID
    )
    SELECT oa.RowID,
           oa.wOARefNo,
           iou.wCompNo,
           iou.wCageCodeIn,
           iou.wTranType,
           iou.wIOUType,
           iou.wDate,
           iou.wCurDateTime,
           iou.wShift,
           iou.wRefNo,
           iou.wCurrCode,
           iou.wAmount,
           iou.wPenaltyRtnAmount,
           iou.wReturnType,
           iou.wPeriodCodeIn,
           iou.wStatus,
           iou.wRollSource,
           iou.wUpdBy,
           iou.wUpdDt,
           0
    FROM dbo.eIOUTran iou
        INNER JOIN dbo.eIOUTranOA oa
            ON (oa.wIOURID = iou.RowID)
    WHERE oa.wCurDateTime >= @pLastOfflineDateTime
          AND oa.wCompNo = @pCompNo;

    BEGIN TRY;

        WITH cteOfflineCnt
        AS (SELECT COUNT(1) AS wRecordCount
            FROM #sDataSet_OfflineOAData),
             cteIOUTranOA
        AS (SELECT COUNT(1) AS wRecordCount
            FROM #sDataSet_IOUTranOAData)
        SELECT @sIsError = 'Y'
        FROM cteOfflineCnt coc,
             cteIOUTranOA cio
        WHERE coc.wRecordCount != cio.wRecordCount;

        IF (@sIsError = 'Y')
        BEGIN
            RAISERROR('Numbers of OA record do not match.', 16, 1);
        END;

        SELECT TOP 1
               @sIsError = 'Y'
        FROM #sDataSet_OfflineOAData oa
            FULL OUTER JOIN #sDataSet_IOUTranOAData iou
                ON (
                       oa.wOARefNo = iou.wOARefNo
                       AND oa.wRefNo = iou.wRefNo
                   )
        WHERE (
                  oa.wOARefNo IS NULL
                  AND oa.wRefNo IS NULL
              )
              OR
              (
                  iou.wOARefNo IS NULL
                  AND iou.wRefNo IS NULL
              );

        IF (@sIsError = 'Y')
        BEGIN
            RAISERROR('Missing OA record is found.', 16, 1);
        END;

        DECLARE @sErrMsg VARCHAR(MAX);

        SELECT @sIsError = 'Y',
               @sErrMsg
                   = CASE
                         WHEN @sErrMsg = '' THEN
                             'OA Ref No : ' + iou.wRefNo + ', Ref No : ' + iou.wOARefNo + ' is incorrect; '
                         ELSE
                             @sErrMsg + 'OA Ref No : ' + iou.wRefNo + ', Ref No : ' + iou.wOARefNo + ' is incorrect; '
                     END
        FROM #sDataSet_OfflineOAData oa
            INNER JOIN #sDataSet_IOUTranOAData iou
                ON (
                       oa.wOARefNo = iou.wOARefNo
                       AND oa.wRefNo = iou.wRefNo
                   )
        WHERE ISNULL(oa.wTranType, '') != ISNULL(iou.wTranType, '')
              OR ISNULL(oa.wIOUType, '') != ISNULL(iou.wIOUType, '')
              OR ISNULL(oa.wCurrCode, '') != ISNULL(iou.wCurrCode, '')
              OR ISNULL(oa.wAmount, 0) != ISNULL(iou.wAmount, 0)
              OR ISNULL(oa.wPenaltyRtnAmount, 0) != ISNULL(iou.wPenaltyRtnAmount, 0)
              OR ISNULL(oa.wReturnType, '') != ISNULL(iou.wReturnType, '')
              OR ISNULL(oa.wRollSource, '') != ISNULL(iou.wRollSource, '');

        IF (@sIsError = 'Y')
        BEGIN

            -- Output mismatch row returned to company
            SELECT oa.RowID,
                   oa.wOARefNo,
                   oa.wCompNo,
                   oa.wCageCodeIn,
                   iou.wTranType,
                   iou.wIOUType,
                   oa.wDate,
                   oa.wCurDateTime,
                   oa.wShift,
                   oa.wRefNo,
                   iou.wCurrCode,
                   iou.wAmount,
                   iou.wPenaltyRtnAmount,
                   iou.wReturnType,
                   oa.wPeriodCodeIn,
                   oa.wStatus,
                   iou.wRollSource,
                   oa.wUpdBy,
                   oa.wUpdDt,
                   oa.wBatchID
            FROM #sDataSet_OfflineOAData oa
                INNER JOIN #sDataSet_IOUTranOAData iou
                    ON (
                           oa.wOARefNo = iou.wOARefNo
                           AND oa.wRefNo = iou.wRefNo
                       )
            WHERE ISNULL(oa.wTranType, '') != ISNULL(iou.wTranType, '')
                  OR ISNULL(oa.wIOUType, '') != ISNULL(iou.wIOUType, '')
                  OR ISNULL(oa.wCurrCode, '') != ISNULL(iou.wCurrCode, '')
                  OR ISNULL(oa.wAmount, 0) != ISNULL(iou.wAmount, 0)
                  OR ISNULL(oa.wPenaltyRtnAmount, 0) != ISNULL(iou.wPenaltyRtnAmount, 0)
                  OR ISNULL(oa.wReturnType, '') != ISNULL(iou.wReturnType, '')
                  OR ISNULL(oa.wRollSource, '') != ISNULL(iou.wRollSource, '');

            RAISERROR(@sErrMsg, 16, 1);
        END;

    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate INT,
                @sProcedureName VARCHAR(100),
                @sRtnCodeLog INT,
                @sErrMessageLog NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @pErrCode = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 70001;
        END;

        SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);

        -- Write Log
        EXEC spa.WriteErrorLog @pMainCompNo,
                               @pMainCompNo,
                               @sProcedureName,
                               @pErrMsg,
                               @sRtnCodeLog OUTPUT,
                               @sErrMessageLog OUTPUT;

    END CATCH;

    IF OBJECT_ID('tempdb..#sDataSet_OfflineOAData') IS NOT NULL
        DROP TABLE #sDataSet_OfflineOAData;
    IF OBJECT_ID('tempdb..#sDataSet_IOUTranOAData') IS NOT NULL
        DROP TABLE #sDataSet_IOUTranOAData;
END;
GO
