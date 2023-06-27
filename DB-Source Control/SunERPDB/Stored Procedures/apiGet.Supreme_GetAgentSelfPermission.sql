SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Supreme_GetAgentSelfPermission]
(
    @pBaseJson   NVARCHAR(MAX),
    @pAgentJson  VARCHAR(MAX),
    @pDialCode   VARCHAR(5),
    @pTel        VARCHAR(50),
    @pResultJson NVARCHAR(MAX) OUTPUT,
    @pErrCode    INT           OUTPUT,
    @pErrMsg     NVARCHAR(200) OUTPUT

/*
	--for SunSupreme get the agents' self permission
	-- refer to mary.AgentPermission_GetSelf

	--testing
	DECLARE @pBaseJson NVARCHAR(MAX) = N'[{"TestMode" : 0,"NonceToken":"", "IsReturnResult" : "Y"}]';
	DECLARE @pAgentJson NVARCHAR(MAX) = N'[{"AgentCodeIn": "1000010856"},{"AgentCodeIn": "97000000010079"}]',
			@pDialCode   VARCHAR(5)    = '852',
			@pTel        VARCHAR(50)   = '12345678';
	DECLARE @pErrCode int = 0, @pErrMsg nvarchar(200) = N'',@pResultJson nvarchar(max)
	EXECUTE [apiGet].[Supreme_GetAgentSelfPermission]  @pBaseJson, @pAgentJson, @pDialCode, @pTel, @pResultJson OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT       
	SELECT @pResultJson, @pErrCode, @pErrMsg
	*/
)
AS
BEGIN TRY
    DECLARE @sBeginTranCount INT = @@TRANCOUNT;
    SELECT @pErrCode = 0, @pErrMsg = N'';

    --declare
    BEGIN
        DECLARE @sNow DATETIME2 = SYSDATETIME();
        DECLARE @sIsReturnResult CHAR(1), @sNonceToken VARCHAR(64), @sTestMode INT = 0; -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test

        DECLARE @sStoredProcedureName VARCHAR(100)
            = '[' + OBJECT_SCHEMA_NAME( @@PROCID ) + '].[' + OBJECT_NAME( @@PROCID ) + ']',
                @sMainCompNo          INT = 95;

        CREATE TABLE #BaseJsonDataTable
        (
            TestMode       INT,
            NonceToken     VARCHAR(64),
            IsReturnResult CHAR(1)
        );

        CREATE TABLE #sTempTable_AgentInfo
        (
            AgentCodeIn VARCHAR(14),
        );
        CREATE TABLE #rtn
        (
            FunctionCode VARCHAR(100)
        );
    END;

    --get data from json and init and checking
    BEGIN
        IF @pAgentJson IS NULL OR ISJSON( @pAgentJson ) = 0
        BEGIN
            SET @pAgentJson = N'[]';

            SET @pErrCode = 1023;
            SET @pErrMsg = 'Invalid value of AgentJson: @pAgentJson=' + @pAgentJson;
            RAISERROR( @pErrMsg, 16, 1 );
        END;

        INSERT INTO #sTempTable_AgentInfo (AgentCodeIn)
        SELECT DISTINCT
               AgentCodeIn
        FROM
               OPENJSON( @pAgentJson )
                   WITH (AgentCodeIn VARCHAR( 14 ));
        --SELECT * FROM #sTempTable_AgentInfo; --testing

        --IF @pBaseJson IS NULL OR ISJSON( @pBaseJson ) = 0
        --BEGIN
        --    SET @pBaseJson = N'[{"TestMode" : 1,"NonceToken":"", "IsReturnResult" : "N"}]';
        --END;
        INSERT INTO #BaseJsonDataTable (TestMode, NonceToken, IsReturnResult)
        SELECT TestMode, NonceToken, IsReturnResult
        FROM
               OPENJSON( @pBaseJson )
                   WITH (TestMode INT '$.TestMode',
                         NonceToken VARCHAR( 64 ) '$.NonceToken',
                         IsReturnResult CHAR( 1 ) '$.IsReturnResult');
        IF EXISTS (SELECT 1 FROM #BaseJsonDataTable b)
        BEGIN
            SELECT TOP 1
                   @sTestMode = ISNULL( b.TestMode, 0 ),
                   @sNonceToken = ISNULL( b.NonceToken, '' ),
                   @sIsReturnResult = ISNULL( b.IsReturnResult, 'N' )
            FROM   #BaseJsonDataTable b;
        END;
        --SELECT @sTestMode, @sNonceToken, @sIsReturnResult; --testing

        IF (ISNULL( @pDialCode, '' ) = '' OR ISNULL( @pTel, '' ) = '')
        BEGIN
            SET @pErrCode = 1024;
            SET @pErrMsg = 'Invalid value of phone info, @pDialCode = ' + @pDialCode + ', @pTel = ' + @pTel;
            RAISERROR( @pErrMsg, 16, 1 );
        END;
    END;

    --insert default agent permission
    BEGIN
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;
        --call set sp
        BEGIN
            DECLARE @pResultJson_set NVARCHAR(MAX), @pBaseJson_set NVARCHAR(MAX), @pAgentJson_set NVARCHAR(MAX);
            DECLARE @rAgentPermission NVARCHAR(MAX), @rAgentPermissionDtl NVARCHAR(MAX);
            SET @pBaseJson_set = (   SELECT @sTestMode AS TestMode, @sNonceToken AS NonceToken, 'N' AS IsReturnResult
                                     FOR JSON PATH);
            -- get the default agent permission and permissionDtl
            EXEC dbo.Supreme_GetDefaultAgentPermissionForInsert @pAgentJson = @pAgentJson,                          -- varchar(max)
                                                                @pDialCode = @pDialCode,                            -- varchar(5)
                                                                @pTel = @pTel,                                      -- varchar(50)
                                                                @rAgentPermission = @rAgentPermission OUTPUT,       -- nvarchar(max)
                                                                @rAgentPermissionDtl = @rAgentPermissionDtl OUTPUT, -- nvarchar(max)
                                                                @pErrCode = @pErrCode OUTPUT,                       -- int
                                                                @pErrMsg = @pErrMsg OUTPUT;                         -- nvarchar(max)
            IF (@pErrCode <> 0)
            BEGIN
                RAISERROR( @pErrMsg, 16, 1 );
            END;
            --SELECT @rAgentPermission, @rAgentPermissionDtl--testing
            --SetSupremeAgentPermissionDtl
            IF ISNULL( @rAgentPermissionDtl, '' ) <> ''
            BEGIN
                EXEC spa.SetSupremeAgentPermissionDtl @pBaseJson = @pBaseJson_set,     -- nvarchar(max)
                                                      @pJson = @rAgentPermissionDtl,   -- nvarchar(max)
                                                      @pResultJson = @pResultJson_set, -- nvarchar(max)
                                                      @pErrCode = @pErrCode OUTPUT,    -- int
                                                      @pErrMsg = @pErrMsg OUTPUT;      -- nvarchar(200)
                IF (@pErrCode <> 0)
                BEGIN
                    RAISERROR( @pErrMsg, 16, 1 );
                END;
            END;
            --SetSupremeAgentPermission
            IF ISNULL( @rAgentPermission, '' ) <> ''
            BEGIN
                EXEC spa.SetSupremeAgentPermission @pBaseJson = @pBaseJson_set,            -- nvarchar(max)
                                                   @pJson = @rAgentPermission,             -- nvarchar(max)
                                                   @pResultJson = @pResultJson_set OUTPUT, -- nvarchar(max)
                                                   @pErrCode = @pErrCode OUTPUT,           -- int
                                                   @pErrMsg = @pErrMsg OUTPUT;             -- nvarchar(200)
                IF (@pErrCode <> 0)
                BEGIN
                    RAISERROR( @pErrMsg, 16, 1 );
                END;
            END;
        END;
        IF @sBeginTranCount = 0 AND @@trancount > 0
        BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;
    END;

    Result:

    INSERT INTO #rtn (FunctionCode)
    SELECT         ap.FunctionCode AS FunctionCode
    FROM           dbo.SupremeAgentPermission ap WITH (NOLOCK)
        INNER JOIN dbo.SupremeAgentPermissionDtl apd
                   ON apd.AgentCodeIn = ap.AgentCodeIn
                  AND apd.DialCode = ap.DialCode
                  AND apd.Tel = ap.Tel
                  AND apd.RecType = ap.RecType
        INNER JOIN #sTempTable_AgentInfo ai
                   ON (apd.RecType = 'AGENT' AND ai.AgentCodeIn = apd.RelateAgentCodeIn)
                   OR (apd.RecType = 'APPAUTH' AND ai.AgentCodeIn = apd.RelateAgentCodeIn)
    WHERE          ap.RecStatus = 'A' AND apd.RecStatus = 'A' AND ap.DialCode = @pDialCode AND ap.Tel = @pTel;

    -- add some alwasy fuction if RecType is AGENT
    IF (   SELECT         COUNT( 1 )
           FROM           dbo.SupremeAgentPermissionDtl apd
               INNER JOIN #sTempTable_AgentInfo ai
                          ON ai.AgentCodeIn = apd.RelateAgentCodeIn
           WHERE          apd.RecStatus = 'A' AND apd.DialCode = @pDialCode AND apd.Tel = @pTel AND apd.RecType = 'AGENT') > 0
    BEGIN
        INSERT INTO #rtn (FunctionCode)
        SELECT p.FunctionCode AS FunctionCode
        FROM   dbo.SupremePermission p
        WHERE  IsAgentUsed = 'Y' AND IsAgentConfig = 'Y' AND IsAgentAlwaysShow = 'Y';
    END;

    SET @pResultJson = (SELECT DISTINCT * FROM #rtn FOR JSON PATH);
    --IF (@sIsReturnResult = 'Y') --always return result
    BEGIN
        SELECT DISTINCT * FROM #rtn;
    END;

    DROP TABLE IF EXISTS #BaseJsonDataTable;
    DROP TABLE IF EXISTS #sTempTable_AgentInfo;
    DROP TABLE IF EXISTS #rtn;

END TRY
BEGIN CATCH
    DROP TABLE IF EXISTS #BaseJsonDataTable;
    DROP TABLE IF EXISTS #sTempTable_AgentInfo;
    DROP TABLE IF EXISTS #rtn;

    DECLARE @sErrorNum          INT,
            @sCatchErrorMessage NVARCHAR(4000),
            @xstate             INT,
            @sProcedureName     VARCHAR(100),
            @sRtnCodeLog        INT,
            @sErrMessageLog     NVARCHAR(4000),
            @sErrorMessage      NVARCHAR(4000);

    SET @sErrorNum = ERROR_NUMBER();
    SET @sCatchErrorMessage = ERROR_MESSAGE();
    SET @xstate = XACT_STATE();
    SET @sProcedureName = OBJECT_NAME( @@PROCID );

    IF ISNULL( @pErrCode, 0 ) = 0
    BEGIN
        SET @pErrCode = 999;
    END;
    SET @sErrorMessage = CONCAT( @pErrMsg, @sCatchErrorMessage );
    IF (@pErrMsg = '')
        SET @pErrMsg = CONCAT( @pErrMsg, @sCatchErrorMessage );

    IF @sBeginTranCount = 0
    BEGIN
        IF @xstate <> 0
            ROLLBACK;

        -- Write Log
        EXEC spa.WriteErrorLog @sMainCompNo,
                               @sMainCompNo,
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
GO
