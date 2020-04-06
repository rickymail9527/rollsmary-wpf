SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetFailedOA]
(
    @pFailedOAXML XML,
    @pMainCompNo INT,
    @pBatchID BIGINT,
    @pFailedDateTime DATETIME2,
    @pErrCode INT OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

    --result set
    --DECLARE @sReturnRowID TABLE (
    --  RowID  BIGINT
    --)     
    --SELECT * FROM @sReturnRowID; RETURN
    --end result

    DECLARE @pIISXML XML,
            @pOfflineFailedOAXML XML,
            @pOfflineOAXML XML,
            @sBeginTranCount INT = 0,
            @sDocHandle INT;

    CREATE TABLE #sDataSet_OfflineFailedOA
    (
        RowID BIGINT,
        wOARefNo VARCHAR(30),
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

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pFailedOAXML;

    INSERT INTO #sDataSet_OfflineFailedOA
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
    SELECT *
    FROM
        OPENXML(@sDocHandle, 'DataSet/Record', 1)
        WITH
        (
            RowID BIGINT,
            wOARefNo VARCHAR(30),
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

    SET @pErrCode = 0;
    SET @pErrMsg = '';
    SET @sBeginTranCount = @@TRANCOUNT;

    BEGIN TRY

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @pOfflineFailedOAXML =
        (
            SELECT ds.RowID,
                   ds.wOARefNo,
                   ds.wCompNo,
                   ds.wCageCodeIn,
                   ds.wTranType,
                   ds.wIOUType,
                   ds.wDate,
                   ds.wCurDateTime,
                   ds.wShift,
                   ds.wRefNo,
                   ds.wCurrCode,
                   ds.wAmount,
                   ds.wPenaltyRtnAmount,
                   ds.wReturnType,
                   ds.wPeriodCodeIn,
                   ds.wStatus,
                   ds.wRollSource,
                   ds.wUpdBy,
                   ds.wUpdDt,
                   ds.wBatchID,
                   'I' AS RecordState
            FROM #sDataSet_OfflineFailedOA ds
            FOR XML RAW('Record'), ROOT('DataSet')
        );

        EXEC [RollsMary_Offline].[spa].[SetOfflineFailedOA] @pOfflineFailedOAXML,
                                                            @pMainCompNo,
                                                            0,
                                                            @pErrCode OUTPUT,
                                                            @pErrMsg OUTPUT;

        IF @pErrCode <> 0
        BEGIN
            RAISERROR(@pErrMsg, @pErrCode, 1);
        END;

        SET @pOfflineOAXML =
        (
            SELECT eoo.RowID,
                   eoo.wOARefNo,
                   eoo.wCompNo,
                   eoo.wCageCodeIn,
                   eoo.wTranType,
                   eoo.wIOUType,
                   eoo.wDate,
                   eoo.wCurDateTime,
                   eoo.wShift,
                   eoo.wRefNo,
                   eoo.wCurrCode,
                   eoo.wAmount,
                   eoo.wPenaltyRtnAmount,
                   eoo.wReturnType,
                   eoo.wPeriodCodeIn,
                   'P' AS wStatus,
                   eoo.wRollSource,
                   eoo.wUpdBy,
                   @pFailedDateTime AS wUpdDt,
                   eoo.wBatchID,
                   'U' AS RecordState
            FROM RollsMary_Offline.dbo.eOfflineOA eoo
                INNER JOIN #sDataSet_OfflineFailedOA ds
                    ON ds.RowID = eoo.RowID
            FOR XML RAW('Record'), ROOT('DataSet')
        );

        EXEC [RollsMary_Offline].[spa].[SetOfflineOA] @pOfflineOAXML,
                                                      @pMainCompNo,
                                                      0,
                                                      @pErrCode OUTPUT,
                                                      @pErrMsg OUTPUT;

        IF @pErrCode <> 0
        BEGIN
            RAISERROR(@pErrMsg, @pErrCode, 1);
        END;

        SET @pIISXML =
        (
            SELECT DISTINCT
                   mi.RowID,
                   mi.wAddress,
                   mi.wHQ,
                   mi.wMaster,
                   mi.wSlave,
                   mi.wStatus,
                   '-' AS wIsOnline,
                   mi.wLastCheckDateTime,
                   mi.wLastOfflineDateTime,
                   mi.wSignalRURL
            FROM RollsMary.dbo.mIIS mi
                INNER JOIN dbo.mIISComp mic
                    ON mic.wRefRID = mi.RowID
            WHERE mic.wCompNo = @pMainCompNo
            FOR XML RAW('Record'), ROOT('DataSet')
        );

        EXEC [RollsMary].[spa].[SetIIS] @pIISXML, @pErrCode, @pErrMsg;

        IF @pErrCode <> 0
        BEGIN
            RAISERROR(@pErrMsg, @pErrCode, 1);
        END;

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            COMMIT;
        END;

    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate INT,
                @sProcedureName VARCHAR(100),
                @sRtnCodeLog INT,
                @sErrMessageLog NVARCHAR(4000);

        SELECT @sErrorNum = ERROR_NUMBER(),
               @sCatchErrorMessage = ERROR_MESSAGE(),
               @xstate = XACT_STATE(),
               @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0
           AND
           (
               @xstate = 1
               OR @xstate = -1
           )
        BEGIN
            -- transaction created within this sp
            ROLLBACK;
        END;

        -- Write Log
        EXEC spa.WriteErrorLog @pMainCompNo,
                               @pMainCompNo,
                               @sProcedureName,
                               @pErrMsg,
                               @sRtnCodeLog OUTPUT,
                               @sErrMessageLog OUTPUT;
    END CATCH;

    EXEC sp_xml_removedocument @sDocHandle;
    IF OBJECT_ID('tempdb..#sDataSet_OfflineFailedOA') IS NOT NULL
        DROP TABLE #sDataSet_OfflineFailedOA;
END;
GO
