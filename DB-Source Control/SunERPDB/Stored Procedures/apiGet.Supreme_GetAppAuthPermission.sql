SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Supreme_GetAppAuthPermission]
(
    @pBaseJson        NVARCHAR(MAX),
    @pAgentCodeIn     VARCHAR(30),
    @pDialCode        VARCHAR(5),
    @pTel             VARCHAR(50),
    @pAuthAgentCodeIn VARCHAR(30),
    @pAuthDialCode    VARCHAR(5),
    @pAuthTel         VARCHAR(50),
    @pResultJson      NVARCHAR(MAX) OUTPUT,
    @pErrCode         INT           OUTPUT,
    @pErrMsg          NVARCHAR(200) OUTPUT

/*
	--for SunSupreme get the agent app auth permission list
	-- refer to mary.AgentPermission_GetAgents
	DECLARE @pResultJson NVARCHAR(MAX), @pErrCode INT, @pErrMsg NVARCHAR(200);
	EXEC [apiGet].[supreme_GetAppAuthPermission] @pBaseJson = N'{"macAddress": "1:2:3:4","ipAddr": "127.0.0.1","datetime": "2021-10-28T18:01:58.3981177+08:00","updBy": 1,"lastUpdDt": "2021-10-28T18:01:58.3981505+08:00","appType": "MACAU"}', -- nvarchar(max)
                                                @pAgentCodeIn = '1000010180',                                                                                                                                                               -- varchar(14)
                                                @pDialCode = '852',                                                                                                                                                                             -- varchar(5)
                                                @pTel = '77777777',                                                                                                                                                                                     -- varchar(50)
												 @pAuthAgentCodeIn = '1000010180',                                                                                                                                                               -- varchar(14)
                                                @pAuthDialCode = '852',                                                                                                                                                                         -- varchar(5)
                                                @pAuthTel = '77779999',                                                                                                                                                                         -- varchar(50)
												 @pResultJson = @pResultJson OUTPUT,                                                                                                                                                             -- nvarchar(max)
												 @pErrCode = @pErrCode OUTPUT,                                                                                                                                                                   -- int
												 @pErrMsg = @pErrMsg OUTPUT;                                                                                                                                                                     -- nvarchar(200)
	SELECT @pResultJson, @pErrCode, @pErrMsg;
	*/
)
AS
BEGIN TRY
    DECLARE @sBeginTranCount INT = @@TRANCOUNT;
    SELECT @pErrCode = 0, @pErrMsg = N'';

    --declare
    BEGIN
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

        DECLARE @sOwnerAgentCodeIn VARCHAR(30), @sOwnerDialCode VARCHAR(5), @sOwnerTel VARCHAR(50);
    END;

    --get data from json and init
    BEGIN
        IF ((ISNULL( @pAuthAgentCodeIn, '' ) = '' OR ISNULL( @pAuthDialCode, '' ) = '' OR ISNULL( @pAuthTel, '' ) = '')
             AND (ISNULL( @pAgentCodeIn, '' ) = '' OR ISNULL( @pDialCode, '' ) = '' OR ISNULL( @pTel, '' ) = ''))
        BEGIN

            SET @pErrCode = 1023;
            SET @pErrMsg
                = 'Invalid value of Agent Info: @pAuthAgentCodeIn=' + ISNULL( @pAuthAgentCodeIn, 'NULL' )
                  + ', @pAuthDialCode=' + ISNULL( @pAuthDialCode, 'NULL' ) + ', @pAuthTel='
                  + ISNULL( @pAuthTel, 'NULL' ) + ', @pAgentCodeIn=' + ISNULL( @pAgentCodeIn, 'NULL' )
                  + ', @pDialCode=' + ISNULL( @pDialCode, 'NULL' ) + ', @pTel=' + ISNULL( @pTel, 'NULL' );
            RAISERROR( @pErrMsg, 16, 1 );
        END;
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
        CREATE TABLE #rtn
        (
            [AgentCodeIn]  VARCHAR(14)  NOT NULL,
            [DialCode]     VARCHAR(5)   NOT NULL,
            [Tel]          VARCHAR(50)  NOT NULL,
            [FunctionCode] VARCHAR(100) NOT NULL,
            [RecType]      VARCHAR(10),
            [RecStatus]    CHAR(1)
        );
    --SELECT @sTestMode, @sNonceToken, @sIsReturnResult; --testing
    -- SELECT @sOwnerAgentCodeIn = d.AgentCodeIn, @sOwnerDialCode = d.DialCode, @sOwnerTel = d.Tel
    -- FROM   dbo.SupremeAppAuthSettingDtl d
    -- WHERE  d.AppAuthAgentCodeIn = @pAuthAgentCodeIn
    --    AND d.AppAuthDialCode = @pAuthDialCode
    --    AND d.AppAuthTel = @pAuthTel
    --    AND d.RecStatus = 'A';
    -- IF @pAuthAgentCodeIn IS NOT NULL
    --AND (@sOwnerDialCode <> @pDialCode OR @sOwnerTel <> @pTel OR @sOwnerAgentCodeIn <> @pAgentCodeIn)
    -- BEGIN
    --     SET @pErrCode = 1031;
    --     SET @pErrMsg
    --         = 'the authAgentCode is not related to owneragentCode: @pAuthAgentCodeIn=' + ISNULL( @pAuthAgentCodeIn, 'NULL' )
    --           + ', @pAuthDialCode=' + ISNULL( @pAuthDialCode, 'NULL' ) + ', @pAuthTel='
    --           + ISNULL( @pAuthTel, 'NULL' ) + ', @pAgentCodeIn=' + ISNULL( @pAgentCodeIn, 'NULL' )
    --           + ', @pDialCode=' + ISNULL( @pDialCode, 'NULL' ) + ', @pTel=' + ISNULL( @pTel, 'NULL' );
    --     RAISERROR( @pErrMsg, 16, 1 );
    -- END;
    END;

    --insert default agent permission of owner
    IF (ISNULL( @pAuthAgentCodeIn, '' ) <> '')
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
            SET @pAgentJson_set = (SELECT @pAgentCodeIn AS AgentCodeIn FOR JSON PATH);
            -- get the default agent permission and permissionDtl
            EXEC dbo.Supreme_GetDefaultAgentPermissionForInsert @pAgentJson = @pAgentJson_set,                      -- varchar(max)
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

    IF (ISNULL(@pAuthAgentCodeIn,'') <>'')
    BEGIN
        ;WITH
         authOwner AS
            (   SELECT op.FunctionCode, op.RecStatus
                FROM   dbo.SupremeAgentPermission op
                WHERE  op.AgentCodeIn = @pAgentCodeIn
                   AND op.DialCode = @pDialCode
                   AND op.Tel = @pTel
                   AND op.FunctionCode <> 'Transfer' --授權用戶可以為這個電話號設定, 他自身已有的權限, 不包括 "轉帳"
                   AND op.RecStatus = 'A')
        INSERT INTO          #rtn (AgentCodeIn, DialCode, Tel, FunctionCode, RecType, RecStatus)
        SELECT        p.AgentCodeIn,
                      p.DialCode,
                      p.Tel,
                      ao.FunctionCode,
                      'APPAUTH' AS RecType,
                      CASE WHEN p.RecStatus IS NOT NULL THEN p.RecStatus ELSE 'T' END AS RecStatus
        FROM          authOwner ao
            LEFT JOIN dbo.SupremeAgentPermission p --skip those permission owner without
                      ON ao.FunctionCode = p.FunctionCode
        WHERE         p.AgentCodeIn = @pAuthAgentCodeIn
                  AND p.DialCode = @pAuthDialCode
                  AND p.Tel = @pAuthTel
                  AND p.RecType = 'APPAUTH';
    END;
    ELSE --if authAuth not exist, direct get partent permission
    BEGIN
        INSERT INTO          #rtn (AgentCodeIn, DialCode, Tel, FunctionCode, RecType, RecStatus)
        SELECT @pAgentCodeIn AS AgentCodeIn,
               @pDialCode AS DialCode,
               @pTel AS Tel,
               op.FunctionCode,
               'APPAUTH' AS RecType,
               'T' AS RecStatus
        FROM   dbo.SupremeAgentPermission op
        WHERE  op.AgentCodeIn = @pAgentCodeIn
           AND op.DialCode = @pDialCode
           AND op.Tel = @pTel
           AND op.FunctionCode <> 'Transfer' --授權用戶可以為這個電話號設定, 他自身已有的權限, 不包括 "轉帳"
           AND op.RecStatus = 'A';
    END;
    SET @pResultJson = (SELECT * FROM #rtn FOR JSON PATH);
    --IF (@sIsReturnResult = 'Y')
    BEGIN;
        SELECT * FROM #rtn;
    END;

    DROP TABLE IF EXISTS #BaseJsonDataTable;
    DROP TABLE IF EXISTS #rtn;

END TRY
BEGIN CATCH
    DROP TABLE IF EXISTS #BaseJsonDataTable;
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
