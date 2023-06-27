SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetOfflineStepLogDtl]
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

    DECLARE @sThisTableName VARCHAR(50) = 'eOfflineStepLogDtl',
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
    INTO #sDataSet_SetOfflineStepLogDtl
    FROM
        OPENXML(@sDocHandle, 'DataSet/Record', 1)
        WITH
        (
            RowID BIGINT,
            wOfflineStepLogRID BIGINT,
            wStatus CHAR(1),
            wStartDateTime DATETIME2,
            wEndDateTime DATETIME2,
            wRemark NVARCHAR(500),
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
            FROM #sDataSet_SetOfflineStepLogDtl
            WHERE RecordState = 'I'
        )
        BEGIN
            -- Set RowID by Sequence
            UPDATE #sDataSet_SetOfflineStepLogDtl
            SET RowID = 0
            WHERE RecordState = 'I';

            SELECT @sRecCount = COUNT(*)
            FROM #sDataSet_SetOfflineStepLogDtl;

            WHILE @sCurrIndex <= @sRecCount
            BEGIN
                IF EXISTS
                (
                    SELECT 1
                    FROM #sDataSet_SetOfflineStepLogDtl
                    WHERE RecordState = 'I'
                          AND wRowNum = @sCurrIndex
                )
                BEGIN
                    EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
                    UPDATE #sDataSet_SetOfflineStepLogDtl
                    SET RowID = @sRowID
                    WHERE wRowNum = @sCurrIndex;
                END;
                SET @sCurrIndex = @sCurrIndex + 1;
            END;

            INSERT INTO [dbo].[eOfflineStepLogDtl]
            (
                RowID,
                wOfflineStepLogRID,
                wStatus,
                wStartDateTime,
                wEndDateTime,
                wRemark,
                wUpdDt
            )
            SELECT RowID,
                   wOfflineStepLogRID,
                   wStatus,
                   wStartDateTime,
                   wEndDateTime,
                   wRemark,
                   wUpdDt
            FROM #sDataSet_SetOfflineStepLogDtl
            WHERE RecordState = 'I';
        END;

        IF EXISTS
        (
            SELECT 1
            FROM #sDataSet_SetOfflineStepLogDtl
            WHERE RecordState = 'U'
        )
        BEGIN
            UPDATE osld_t
            SET wOfflineStepLogRID = tmp.wOfflineStepLogRID,
                wStatus = tmp.wStatus,
                wStartDateTime = tmp.wStartDateTime,
                wEndDateTime = tmp.wEndDateTime,
                wRemark = tmp.wRemark,
                wUpdDt = @sNow
            FROM [dbo].[eOfflineStepLogDtl] osld_t
                INNER JOIN #sDataSet_SetOfflineStepLogDtl tmp
                    ON osld_t.RowID = tmp.RowID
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
            FROM #sDataSet_SetOfflineStepLogDtl;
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
    IF OBJECT_ID('tempdb..#sDataSet_SetOfflineStepLogDtl') IS NOT NULL
        DROP TABLE #sDataSet_SetOfflineStepLogDtl;
END;
GO
