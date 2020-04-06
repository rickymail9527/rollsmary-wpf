SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetOfflineStepLog]
(
    @pXML XML,
    @pMainCompNo INT,
    @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken VARCHAR(64),
    @pReturnResultSet CHAR(1) = 'N',
    @pOfflineStepLogRID BIGINT OUTPUT,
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

    DECLARE @sThisTableName VARCHAR(50) = 'eOfflineStepLog',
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
    INTO #sDataSet_SetOfflineStepLog
    FROM
        OPENXML(@sDocHandle, 'DataSet/Record', 1)
        WITH
        (
            RowID BIGINT,
            wOfflineStepRID BIGINT,
            wTranRID BIGINT,
            wCompNo INT,
            wStatus CHAR(1),
            wParams NVARCHAR(MAX),
            wUpdDt DATETIME2,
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
            FROM #sDataSet_SetOfflineStepLog
            WHERE RecordState = 'I'
        )
        BEGIN
            -- Set RowID by Sequence
            UPDATE #sDataSet_SetOfflineStepLog
            SET RowID = 0
            WHERE RecordState = 'I';

            SELECT @sRecCount = COUNT(*)
            FROM #sDataSet_SetOfflineStepLog;

            WHILE @sCurrIndex <= @sRecCount
            BEGIN
                IF EXISTS
                (
                    SELECT 1
                    FROM #sDataSet_SetOfflineStepLog
                    WHERE RecordState = 'I'
                          AND wRowNum = @sCurrIndex
                )
                BEGIN
                    EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
                    UPDATE #sDataSet_SetOfflineStepLog
                    SET RowID = @sRowID
                    WHERE wRowNum = @sCurrIndex;
                END;
                SET @sCurrIndex = @sCurrIndex + 1;
            END;

            INSERT INTO [dbo].[eOfflineStepLog]
            (
                RowID,
                wOfflineStepRID,
                wTranRID,
                wCompNo,
                wStatus,
                wParams,
                wUpdDt
            )
            SELECT RowID,
                   wOfflineStepRID,
                   wTranRID,
                   wCompNo,
                   wStatus,
                   wParams,
                   wUpdDt
            FROM #sDataSet_SetOfflineStepLog
            WHERE RecordState = 'I';
        END;

        IF EXISTS
        (
            SELECT 1
            FROM #sDataSet_SetOfflineStepLog
            WHERE RecordState = 'U'
        )
        BEGIN
            UPDATE osl_t
            SET wOfflineStepRID = tmp.wOfflineStepRID,
                wTranRID = tmp.wTranRID,
                wCompNo = tmp.wCompNo,
                wStatus = tmp.wStatus,
                wParams = tmp.wParams,
                wUpdDt = @sNow
            FROM [dbo].[eOfflineStepLog] osl_t
                INNER JOIN #sDataSet_SetOfflineStepLog tmp
                    ON osl_t.RowID = tmp.RowID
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
            FROM #sDataSet_SetOfflineStepLog;
        END;

        SELECT TOP 1
               @pOfflineStepLogRID = RowID
        FROM #sDataSet_SetOfflineStepLog;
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
    IF OBJECT_ID('tempdb..#sDataSet_SetOfflineStepLog') IS NOT NULL
        DROP TABLE #sDataSet_SetOfflineStepLog;
END;
GO
