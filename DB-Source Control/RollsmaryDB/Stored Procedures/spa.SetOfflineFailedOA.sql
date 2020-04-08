SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetOfflineFailedOA]
(
    @pXML XML,
    @pMainCompNo INT,
    @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken VARCHAR(64),
    @pReturnResultSet CHAR(1) = 'N',
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    ----------result set-----------
    --DECLARE @sResultSet TABLE (
    --  RowID  BIGINT
    --)     
    --SELECT * FROM @sResultSet; RETURN
    ---------end result set--------

    DECLARE @sThisTableName VARCHAR(50) = 'eOfflineFailedOA',
            @sBeginTranCount INT = 0,
            @sDocHandle INT,
            @sRecCount INT = 0,
            @sCurrIndex INT = 1,
            @sRowID BIGINT = 0,
            @sNow DATETIME2 = dbo.fnUTC8Now();

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg = '';

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    SELECT wRowNum = ROW_NUMBER() OVER (ORDER BY wUpdDt),
           *
    INTO #sDataSet_SetOfflineFailedOA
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
            wCurDateTime DATETIME2,
            wShift CHAR(1),
            wRefNo VARCHAR(15),
            wCurrCode VARCHAR(3),
            wAmount NUMERIC,
            wPenaltyRtnAmount NUMERIC,
            wReturnType VARCHAR(10),
            wPeriodCodeIn VARCHAR(14),
            wStatus CHAR(1),
            wRollSource VARCHAR(15),
            wUpdBy BIGINT,
            wUpdDt DATETIME2,
            wBatchID BIGINT,
            RecordState VARCHAR(1)
        );
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        IF EXISTS
        (
            SELECT 1
            FROM dbo.eOfflineFailedOA eoo
                INNER JOIN #sDataSet_SetOfflineFailedOA tmp
                    ON eoo.RowID = tmp.RowID
            WHERE tmp.RowID > 0
                  AND soo.RecordState = 'I'
        )
        BEGIN
			-- Change to update support retry feature.
			UPDATE tmp
			SET tmp.RecordState = 'U'
			FROM dbo.eOfflineFailedOA eoo
            INNER JOIN #sDataSet_SetOfflineFailedOA tmp
                ON eoo.RowID = tmp.RowID
			WHERE tmp.RowID > 0
                  AND soo.RecordState = 'I';
        END;

        IF EXISTS
        (
            SELECT 1
            FROM #sDataSet_SetOfflineFailedOA
            WHERE RecordState = 'I'
        )
        BEGIN
            INSERT INTO [dbo].[eOfflineFailedOA]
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
            SELECT RowID,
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
            FROM #sDataSet_SetOfflineFailedOA
            WHERE RecordState = 'I';
        END;

        IF EXISTS
        (
            SELECT 1
            FROM #sDataSet_SetOfflineFailedOA
            WHERE RecordState = 'U'
        )
        BEGIN
            UPDATE ofoa_t
            SET wOARefNo = tmp.wOARefNo,
                wCompNo = tmp.wCompNo,
                wCageCodeIn = tmp.wCageCodeIn,
                wTranType = tmp.wTranType,
                wIOUType = tmp.wIOUType,
                wDate = tmp.wDate,
                wCurDateTime = tmp.wCurDateTime,
                wShift = tmp.wShift,
                wRefNo = tmp.wRefNo,
                wCurrCode = tmp.wCurrCode,
                wAmount = tmp.wAmount,
                wPenaltyRtnAmount = tmp.wPenaltyRtnAmount,
                wReturnType = tmp.wReturnType,
                wPeriodCodeIn = tmp.wPeriodCodeIn,
                wStatus = tmp.wStatus,
                wRollSource = tmp.wRollSource,
                wUpdBy = tmp.wUpdBy,
                wUpdDt = tmp.wUpdDt,
                wBatchID = tmp.wBatchID
            FROM [dbo].[eOfflineFailedOA] ofoa_t
                INNER JOIN #sDataSet_SetOfflineFailedOA tmp
                    ON ofoa_t.RowID = tmp.RowID
            WHERE tmp.RecordState = 'U';
        END;

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;

        -- Return RowID List
        IF @pReturnResultSet = 'Y'
        BEGIN
            SELECT RowID
            FROM #sDataSet_SetOfflineFailedOA;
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

        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate != 0
                ROLLBACK;

            -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo,
                                   @pMainCompNo,
                                   @sProcedureName,
                                   @pErrMsg,
                                   @sRtnCodeLog OUTPUT,
                                   @sErrMessageLog OUTPUT;
        END;
        ELSE
            THROW;

    END CATCH;

    EXEC sp_xml_removedocument @sDocHandle;
    IF OBJECT_ID('tempdb..#sDataSet_SetOfflineFailedOA') IS NOT NULL
        DROP TABLE #sDataSet_SetOfflineFailedOA;
END;
GO
