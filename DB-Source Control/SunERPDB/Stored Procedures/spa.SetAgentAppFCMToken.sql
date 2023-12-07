SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetAgentAppFCMToken]
(
    @pBaseJson NVARCHAR(MAX), --TestMode, NonceToken & LastUpdDT
    @pJson NVARCHAR(MAX),
    @pMainCompNo INT,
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

    DECLARE @sThisTableName VARCHAR(50) = 'AgentAppFCMToken',
            @sBeginTranCount INT = 0,
            @sRecCount INT = 0,
            @sCurrIndex INT = 1,
            @sRowID BIGINT = 0,
            @sNow DATETIME2 = dbo.fnUTC8Now();

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg = '';

    ----------Base Param------------------------------------
    DECLARE @sTestMode INT = 0,                         -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
            @sNonceToken VARCHAR(64) = '',
            @sLastUpdDT DATETIME2(7) = dbo.fnUTC8Now(); -- For Checking Update is valid

    SELECT *
    INTO #sBaseDataSet_AgentAppFCMToken
    FROM
        OPENJSON(@pBaseJson)
        WITH
        (
            TestMode INT,
            NonceToken VARCHAR(64),
            LastUpdDT DATETIME2(7)
        );

    IF EXISTS (SELECT 1 FROM #sBaseDataSet_AgentAppFCMToken ds)
    BEGIN
        SELECT TOP 1
               @sTestMode = ISNULL(ds.TestMode, 0),
               @sNonceToken = ISNULL(ds.NonceToken, ''),
               @sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
        FROM #sBaseDataSet_AgentAppFCMToken ds;
    END;
    ---------- END Base Param------------------------------------

    SELECT RowNum = ROW_NUMBER() OVER (ORDER BY CrtTimestamp),
           *
    INTO #sDataSet_SetAgentAppFCMToken
    FROM
        OPENJSON(@pJson)
        WITH
        (
            DialCode VARCHAR(5),
            Tel VARCHAR(20),
            AppId VARCHAR(80),
            FCMToken VARCHAR(200),
            UpdDT DATETIME2(7),
            CrtTimestamp DATETIME2(7),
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
            FROM #sDataSet_SetAgentAppFCMToken
            WHERE RecordState = 'I'
        )
        BEGIN
            MERGE INTO [dbo].[AgentAppFCMToken] AS t
            USING
            (
                SELECT *
                FROM #sDataSet_SetAgentAppFCMToken
                WHERE RecordState = 'I'
            ) AS s
            ON (
                   t.DialCode = s.DialCode
                   AND t.Tel = s.Tel
                   AND t.AppId = s.AppId
               )
            WHEN MATCHED THEN
                UPDATE SET t.FCMToken = s.FCMToken,
                           t.UpdDT = @sNow
            WHEN NOT MATCHED THEN
                INSERT
                (
                    DialCode,
                    Tel,
                    AppId,
                    FCMToken,
                    UpdDT,
                    CrtTimestamp
                )
                VALUES
                (s.DialCode, s.Tel, s.AppId, s.FCMToken, @sNow, @sNow);
        END;

        IF EXISTS
        (
            SELECT 1
            FROM #sDataSet_SetAgentAppFCMToken
            WHERE RecordState = 'U'
        )
        BEGIN
            UPDATE aafcmt_t
            SET FCMToken = tmp.FCMToken,
                UpdDT = @sNow
            FROM [dbo].[AgentAppFCMToken] aafcmt_t
                INNER JOIN #sDataSet_SetAgentAppFCMToken tmp
                    ON aafcmt_t.DialCode = tmp.DialCode
                       AND aafcmt_t.Tel = tmp.Tel
                       AND aafcmt_t.AppId = tmp.AppId
            WHERE tmp.RecordState = 'U';
        END;

        IF EXISTS
        (
            SELECT 1
            FROM #sDataSet_SetAgentAppFCMToken
            WHERE RecordState = 'D'
        )
        BEGIN
            --;THROW 70002, 'Deleted operation is not allowed', 1;

            -- Delete by AppId (Logout)
            DELETE aafcmt_t
            FROM [dbo].[AgentAppFCMToken] aafcmt_t
                INNER JOIN #sDataSet_SetAgentAppFCMToken tmp
                    ON aafcmt_t.DialCode = tmp.DialCode
                       AND aafcmt_t.Tel = tmp.Tel
                       AND aafcmt_t.AppId = tmp.AppId
            WHERE tmp.RecordState = 'D';

            -- Delete by FCM Token (Invalid token)
            DELETE aafcmt_t
            FROM [dbo].[AgentAppFCMToken] aafcmt_t
                INNER JOIN #sDataSet_SetAgentAppFCMToken tmp
                    ON aafcmt_t.FCMToken = tmp.FCMToken
            WHERE tmp.RecordState = 'D';
        END;

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;

        -- Return RowID List
        IF @pReturnResultSet = 'Y'
        BEGIN
            SELECT RowNum,
                   DialCode,
                   Tel,
                   AppId
            FROM #sDataSet_SetAgentAppFCMToken;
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

        IF @pErrMsg = ''
        BEGIN
            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
        END;

        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;

            -- Write Log	
            EXEC spa.WriteErrorLog @pMainCompNo,
                                   @pMainCompNo,
                                   'DB',
                                   'ERROR',
                                   @sProcedureName,
                                   @pErrMsg,
                                   @sRtnCodeLog OUTPUT,
                                   @sErrMessageLog OUTPUT;

        END;
        ELSE
            THROW;

    END CATCH;

    IF OBJECT_ID('tempdb..#sDataSet_SetAgentAppFCMToken') IS NOT NULL
        DROP TABLE #sDataSet_SetAgentAppFCMToken;
END;
GO
