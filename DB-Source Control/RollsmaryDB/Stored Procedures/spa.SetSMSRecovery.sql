SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSMSRecovery]
(
    /*
    */

    @pXML        XML,
    @pMainCompNo INT,
    @pNonceToken VARCHAR(64),
    @pErrCode    INT           = 0 OUTPUT,
    @pErrMsg     NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @sThisTableName VARCHAR(50) = 'eSMSRecovery', -- For RowID
            @sBeginTranCount INT = 0,
            @sLoopStart INT = 1,
            @sRowID BIGINT = 0,
            @sDocHandle INT,
            @sNow DATETIME2 = dbo.fnUTC8Now(),
            @sRecordCnt INT = 0;

    DECLARE @sReturnRowID TABLE
    (
        RowID BIGINT
    );

    --SELECT *
    --FROM @sReturnRowID;
    --RETURN;

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg = '';

    EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    --  eSMSRecovery
    SELECT ROW_NUMBER() OVER (ORDER BY RowID) AS wRowNum,
           *
    INTO #sDataSet_SetSMSRecovery
    FROM
        OPENXML(@sDocHandle, 'DataSet/Record', 1)
        WITH
        (
            RowID BIGINT,
            wReferRid BIGINT,
            wType VARCHAR(50),
            wCurDateTime DATETIME2(7),
            wIsRecovered CHAR(1),
            wRecoverDateTime DATETIME2,
			wJsonRequest NVARCHAR(MAX),
            wJsonContent NVARCHAR(MAX),
            RecordState VARCHAR(1)
        );

    -- better don't put everything within try, for example
    -- getting mSysTable value
    -- getting currency, period, mCompany ...

    SELECT @sRecordCnt = COUNT(*)
    FROM #sDataSet_SetSMSRecovery;

    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sLoopStart = 1;
        WHILE (@sLoopStart <= @sRecordCnt)
        BEGIN
            IF
            (
                SELECT RecordState
                FROM #sDataSet_SetSMSRecovery
                WHERE wRowNum = @sLoopStart
            ) = 'I'
            BEGIN

                INSERT INTO dbo.eSMSRecovery
                (
                    wReferRid,
                    wType,
                    wCurDateTime,
                    wIsRecovered,
                    wRecoverDateTime,
					wJsonRequest,
                    wJsonContent
                )
                OUTPUT Inserted.RowID
                INTO @sReturnRowID
                SELECT
                    -- Can use select dbo.fnGetAllFieldNameInTable('eSMSRecovery','','N','N','N','') to get below string
                    wReferRid,
                    wType,
                    ISNULL(wCurDateTime, @sNow),
                    wIsRecovered,
                    wRecoverDateTime,
					wJsonRequest,
                    wJsonContent
                FROM #sDataSet_SetSMSRecovery
                WHERE wRowNum = @sLoopStart;

            END;
            ELSE IF
            (
                SELECT RecordState
                FROM #sDataSet_SetSMSRecovery
                WHERE wRowNum = @sLoopStart
            ) = 'U'
            BEGIN

                UPDATE ct
                SET ct.wReferRid = tmp.wReferRid,
                    ct.wType = tmp.wType,
                    ct.wCurDateTime = tmp.wCurDateTime,
                    ct.wIsRecovered = tmp.wIsRecovered,
                    ct.wRecoverDateTime = tmp.wRecoverDateTime,
					ct.wJsonRequest = tmp.wJsonRequest,
                    ct.wJsonContent = tmp.wJsonContent
                FROM dbo.eSMSRecovery AS ct
                INNER JOIN #sDataSet_SetSMSRecovery AS tmp
                    ON ct.RowID = tmp.RowID
                       AND tmp.wRowNum = @sLoopStart;


            END;

            SET @sLoopStart = @sLoopStart + 1;
        END;

        -- Return RowID affected
        SELECT RowID AS RowID
        FROM #sDataSet_SetSMSRecovery
        WHERE RowID IS NOT NULL
        UNION
        SELECT srri.RowID
        FROM @sReturnRowID AS srri;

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

    EXEC sys.sp_xml_removedocument @sDocHandle;
END;





GO
