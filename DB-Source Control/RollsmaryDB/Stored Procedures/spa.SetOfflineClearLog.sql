SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetOfflineClearLog]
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

    DECLARE @sThisTableName VARCHAR(50) = 'eOfflineClearLog',
            @sBeginTranCount INT = 0,
            @sDocHandle INT,
            @sRecCount INT = 0,
            @sCurrIndex INT = 1,
            @sRowID BIGINT = 0,
            @sNow DATETIME2 = dbo.fnUTC8Now(),
            @sDbName VARCHAR(100),
            @sSql NVARCHAR(MAX);

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg = '';

    SELECT @sDbName = DB_NAME();

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    SELECT *
    INTO #sDataSet_SetOfflineClearLog
    FROM
        OPENXML(@sDocHandle, 'DataSet/Record', 1)
        WITH
        (
            RowID BIGINT,
            wDateTime DATETIME2,
            wActionDesc NVARCHAR(1000),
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
            FROM #sDataSet_SetOfflineClearLog
            WHERE RecordState = 'I'
        )
        BEGIN
            SET @sSql
                = N'INSERT  INTO ' + @sDbName
                  + N'_Sync.[dbo].[eOfflineClearLog](wDateTime, wActionDesc) SELECT wDateTime, wActionDesc FROM #sDataSet_SetOfflineClearLog WHERE RecordState = ''I''';

            EXECUTE (@sSql);
        END;

        IF EXISTS
        (
            SELECT 1
            FROM #sDataSet_SetOfflineClearLog
            WHERE RecordState = 'U'
        )
        BEGIN
            SET @sSql
                = N'UPDATE ct SET wDateTime = tmp.wDateTime, wActionDesc = tmp.wActionDesc FROM ' + @sDbName
                  + N'_Sync.[dbo].[eOfflineClearLog] ct INNER JOIN #sDataSet_SetOfflineClearLog tmp ON ct.RowID = tmp.RowID WHERE tmp.RecordState = ''U''';

            EXECUTE (@sSql);
        END;

        IF EXISTS
        (
            SELECT 1
            FROM #sDataSet_SetOfflineClearLog
            WHERE RecordState = 'D'
        )
        BEGIN
            ; THROW 70002, 'Deleted operation is not allowed', 1;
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
            FROM #sDataSet_SetOfflineClearLog;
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

    IF OBJECT_ID('tempdb..#sDataSet_SetOfflineClearLog') IS NOT NULL
        DROP TABLE #sDataSet_SetOfflineClearLog;
END;
GO
