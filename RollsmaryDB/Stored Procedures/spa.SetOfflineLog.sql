SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetOfflineLog]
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
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

    ----------result set-----------
    --DECLARE @sResultSet TABLE (
    --  RowID  BIGINT
    --)     
    --SELECT * FROM @sResultSet; RETURN
    ---------end result set--------

    DECLARE @sBeginTranCount INT = 0,
            @sDocHandle INT,
            @sOfflineStepLogXML XML,
            @sOfflineStepLogDtlXML XML,
            @sOfflineStepLogRID BIGINT;

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg = '';

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
    SELECT wRowNum = ROW_NUMBER() OVER (ORDER BY wUpdDt),
           *
    INTO #sDataSet_SetOfflineLog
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
            wStartDateTime DATETIME2,
            wEndDateTime DATETIME2,
            wRemark NVARCHAR(MAX),
            RecordState VARCHAR(1)
        );

    SET @sOfflineStepLogXML =
    (
        SELECT RowID,
               wOfflineStepRID,
               wTranRID,
               wCompNo,
               wStatus,
               wParams,
               wUpdDt,
               RecordState
        FROM #sDataSet_SetOfflineLog
        FOR XML RAW('Record'), ROOT('DataSet')
    );

    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        EXEC spa.SetOfflineStepLog @pXML = @sOfflineStepLogXML,                      -- xml
                                   @pMainCompNo = @pMainCompNo,                      -- int
                                   @pTestMode = @pTestMode,                          -- int
                                   @pNonceToken = @pNonceToken,                      -- varchar(64)
                                   @pReturnResultSet = @pReturnResultSet,            -- char(1)
                                   @pOfflineStepLogRID = @sOfflineStepLogRID OUTPUT, -- bigint
                                   @pErrCode = @pErrCode OUTPUT,                     -- int
                                   @pErrMsg = @pErrMsg OUTPUT;                       -- nvarchar(200)

        IF @pErrCode > 0
        BEGIN
            RAISERROR(@pErrMsg, 16, 1);
        END;

        SET @sOfflineStepLogDtlXML =
        (
            SELECT 0 AS RowID,
                   @sOfflineStepLogRID AS wOfflineStepLogRID,
                   wStatus,
                   wStartDateTime,
                   wEndDateTime,
                   wRemark,
                   wUpdDt,
                   'I' AS RecordState
            FROM #sDataSet_SetOfflineLog
            FOR XML RAW('Record'), ROOT('DataSet')
        );

        EXEC spa.SetOfflineStepLogDtl @pXML = @sOfflineStepLogDtlXML,        -- xml
                                      @pMainCompNo = @pMainCompNo,           -- int
                                      @pTestMode = @pTestMode,               -- int
                                      @pNonceToken = @pNonceToken,           -- varchar(64)
                                      @pReturnResultSet = @pReturnResultSet, -- char(1)
                                      @pErrCode = @pErrCode OUTPUT,          -- int
                                      @pErrMsg = @pErrMsg OUTPUT;            -- nvarchar(200)

        IF @pErrCode > 0
        BEGIN
            RAISERROR(@pErrMsg, 16, 1);
        END;

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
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
    IF OBJECT_ID('tempdb..#sDataSet_SetOfflineLog') IS NOT NULL
        DROP TABLE #sDataSet_SetOfflineLog;
END;
GO
