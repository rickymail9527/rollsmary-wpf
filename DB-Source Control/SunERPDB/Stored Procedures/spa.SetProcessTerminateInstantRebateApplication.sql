SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProcessTerminateInstantRebateApplication]
    @pBaseJson NVARCHAR(MAX),
    @pJson NVARCHAR(MAX),
    @pMainCompNo INT = 10,
    @pIsReturnRID CHAR(1) = 'Y',
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sBeginTranCount INT = 0,
            @sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
            @sUpdDt DATETIME2(7) = dbo.fnUTC8Now(),
            @sNonceToken VARCHAR(64),
            @sAgARowID BIGINT,
            @sAgAAppRID BIGINT,
            @sAgARecStatus CHAR(1),
            @sUpdBy BIGINT;

    CREATE TABLE #tmpDataSet_SetInstantRebateApplication
    (
        RowNum INT,
        InstantRebateApplicationRID BIGINT,
        UpdBy BIGINT,
        UpdDt DATETIME2(7)
    );

    CREATE TABLE #baseInputDatatable
    (
        TestMode INT,
        NonceToken VARCHAR(64)
    );

    INSERT INTO #baseInputDatatable
    (
        TestMode,
        NonceToken
    )
    SELECT TestMode,
           NonceToken
    FROM
        OPENJSON(@pBaseJson)
        WITH
        (
            TestMode INT '$.TestMode',
            NonceToken VARCHAR(64) '$.NonceToken'
        );

    IF EXISTS (SELECT 1 FROM #baseInputDatatable b)
    BEGIN
        SELECT TOP 1
               @sTestMode = ISNULL(b.TestMode, 0),
               @sNonceToken = ISNULL(b.NonceToken, '')
        FROM #baseInputDatatable b;
    END;

    INSERT INTO #tmpDataSet_SetInstantRebateApplication
    (
        RowNum,
        InstantRebateApplicationRID,
        UpdBy,
        UpdDt
    )
    SELECT RowNum = ROW_NUMBER() OVER (ORDER BY InstantRebateApplicationRID),
           InstantRebateApplicationRID,
           UpdBy,
           UpdDt
    FROM
        OPENJSON(@pJson)
        WITH
        (
            InstantRebateApplicationRID BIGINT '$.InstantRebateApplicationRID',
            UpdBy BIGINT '$.UpdBy',
            UpdDt DATETIME2(7) '$.UpdDt'
        );

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg = '';

    BEGIN TRY
        SELECT @sAgARowID = aa.RowID,
               @sAgAAppRID = aa.AppRID,
               @sAgARecStatus = IIF(ira.TokenStatus = 'P', 'T', aa.RecStatus),
               @sUpdBy = tdssira.UpdBy
        FROM dbo.InstantRebateApplication AS ira
            INNER JOIN #tmpDataSet_SetInstantRebateApplication AS tdssira
                ON ira.RowID = tdssira.InstantRebateApplicationRID
            INNER JOIN dbo.AgentApplication AS aa
                ON aa.AppRID = ira.RowID
                   AND aa.RecType = 'INSREBATE_APP'
        WHERE aa.RecStatus = 'A'
              AND ira.TokenStatus = 'P';

        IF ISNULL(@sAgAAppRID, 0) = 0
        BEGIN
            SET @pErrCode = 300;
            SET @pErrMsg = N'token不能被終止';
            RAISERROR(@pErrMsg, 16, 1);
        END;

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        EXEC apiSet.SUN_SetAgentApplication @pAgARowID = @sAgARowID,
                                            @pAgARecType = 'INSREBATE_APP',
                                            @pAgASubRecType = '',
                                            @pAgAExecutedBy = @sUpdBy,
                                            @pAgAAgentCodeIn = NULL,
                                            @pAgARecStatus = @sAgARecStatus,
                                            @pAgAAppliedReason = NULL,
                                            @pAgAExaminedReason = NULL,
                                            @pActionType = 'U',
                                            @pIsExamined = 0,
                                            @pMainCompNo = @pMainCompNo,
                                            @pIndividualJson = NULL,
                                            @pDtlJson = NULL,
                                            @pNeedReturnResult = 0,
                                            @pErrCode = @pErrCode OUTPUT,
                                            @pErrMsg = @pErrMsg OUTPUT;
		IF @pErrCode <> 0 BEGIN
			RAISERROR(@pErrMsg, 16, 1);
		END
        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;

        -- Return RowID affected
        IF (@pIsReturnRID = 'Y')
        BEGIN
            SELECT @sAgAAppRID AS RowID;
        END;

    END TRY
    BEGIN CATCH

        DECLARE @sErrorNum INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate INT,
                @sProcedureName VARCHAR(100),
                @sRtnCodeLog INT,
                @sErrMessageLog NVARCHAR(4000),
                @sErrorMessage NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
        SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
        IF (@pErrMsg = '')
            SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);

        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;
            PRINT @pErrMsg;
            -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo,
                                   @pMainCompNo,
                                   'DB',
                                   'ERROR',
                                   @sProcedureName,
                                   @sErrorMessage,
                                   @sRtnCodeLog OUTPUT,
                                   @sErrMessageLog OUTPUT;


        END;
        ELSE
            THROW;
    END CATCH;


    IF OBJECT_ID('tempdb..#baseInputDatatable') IS NOT NULL
        DROP TABLE #baseInputDatatable;


    IF OBJECT_ID('tempdb..#tmpDataSet_SetInstantRebateApplication') IS NOT NULL
        DROP TABLE #tmpDataSet_SetInstantRebateApplication;

END;
GO
