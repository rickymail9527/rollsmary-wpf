SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[Supreme_SetProcessAgentAuthWithPermission]
(

    --	Description:
    --	************
    --	Sun Supreme process for Update/insert Agent auth and related Permission 
    --	[apiSet].[Supreme_SetProcessAgentAuthPermission]
    --	Remarks: 
    --	********


    /*
    	Example Execution:
    	******************
    DECLARE @pErrCode INT, @pErrMsg NVARCHAR(200), @pResultJson NVARCHAR(MAX);
    EXEC [apiSet].[Supreme_SetProcessAgentAuthWithPermission] @pAgentPermission = N'["SMS","AccountHistory"]',                                                                                                 -- nvarchar(max)
                                                              @pAuthAgentCodeIn = '1000010180',                                                                                                                                                               -- varchar(14)
                                                              @pAuthDialCode = '852',                                                                                                                                                                         -- varchar(5)
                                                              @pAuthTel = '77779999',                                                                                                                                                                         -- varchar(50)
                                                              @pAuthName = N'abc',                                                                                                                                                                            -- nvarchar(100)
                                                              @pAgentCodeIn = '1000010180',                                                                                                                                                               -- varchar(14)
                                                              @pDialCode = '852',                                                                                                                                                                             -- varchar(5)
                                                              @pTel = '77777777',                                                                                                                                                                             -- varchar(50)
                                                              @pAuthProcessType = 'U',                                                                                                                                                                        -- varchar(1)
                                                              @pUpdBy = 0,                                                                                                                                                                                    -- bigint
                                                              @pBaseJson = N'{"LastUpdDT":null,"IsReturnResult":"Y","TestMode":0,"NonceToken":"","AuthByGUID":"719dd24f-87ba-4863-9b67-2252cc8197ba"}', -- nvarchar(max)
                                                              @pErrCode = @pErrCode OUTPUT,                                                                                                                                                                   -- int
                                                              @pErrMsg = @pErrMsg OUTPUT,                                                                                                                                                                     -- nvarchar(200)
                                                              @pResultJson = @pResultJson OUTPUT;                                                                                                                                                             -- nvarchar(max)
    SELECT @pResultJson, @pErrCode, @pErrMsg;
	*/
    --DECLARE	

    @pAgentPermission NVARCHAR(MAX),
    @pAuthAgentCodeIn VARCHAR(14),
    @pAuthDialCode    VARCHAR(5),
    @pAuthTel         VARCHAR(50),
    @pAuthName        NVARCHAR(100),
    @pAgentCodeIn     VARCHAR(14), -- the agent who give out auth
    @pDialCode        VARCHAR(5),
    @pTel             VARCHAR(50),
    @pAuthProcessType VARCHAR(1),  -- I/U/D of auth account
    @pUpdBy           BIGINT,
    @pBaseJson        NVARCHAR(MAX),
    @pErrCode         INT           OUTPUT,
    @pErrMsg          NVARCHAR(200) OUTPUT,
    @pResultJson      NVARCHAR(MAX) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;

    /*
	
	*/

    --declare and init
    BEGIN
        DECLARE @pJson NVARCHAR(MAX);

        DECLARE @sBeginTranCount INT          = 0,
                @sNow            DATETIME2(7) = dbo.fnUTC8Now(),
                @sIsReturnResult CHAR(1),
                @sTestMode       INT          = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
                @sNonceToken     VARCHAR(64),
                @sIsAdminConfig  CHAR(1),
                @sLoopStart      INT          = 1,
                @sLoopCount      INT,
                @sFunctionCode   VARCHAR(100) = '',
                @sRecStatus      CHAR(1)      = '',
                @sMainCompNo     INT          = 95;

        DECLARE @sAgentCodeIn_Authed VARCHAR(14);

        DECLARE @BaseJsonDataTable TABLE
        (
            TestMode       INT,
            NonceToken     VARCHAR(64),
            IsReturnResult CHAR(1)
        );
        DECLARE @pBaseJson_set NVARCHAR(MAX)
            =   (   SELECT @sTestMode AS TestMode, @sNonceToken AS NonceToken, 'N' AS IsReturnResult
                    FOR JSON PATH);
        CREATE TABLE #sPermissionChange
        (
            RowId        INT IDENTITY(1, 1) PRIMARY KEY,
            FunctionCode VARCHAR(100),
            RecStatus    CHAR(1),
        );


        INSERT INTO @BaseJsonDataTable (TestMode, NonceToken, IsReturnResult)
        SELECT TestMode, NonceToken, IsReturnResult
        FROM
               OPENJSON( @pBaseJson )
                   WITH (TestMode INT '$.TestMode',
                         NonceToken VARCHAR( 64 ) '$.NonceToken',
                         IsReturnResult CHAR( 1 ) '$.IsReturnResult');

        IF EXISTS (SELECT 1 FROM @BaseJsonDataTable b)
        BEGIN
            SELECT TOP 1
                   @sTestMode = ISNULL( b.TestMode, 0 ),
                   @sNonceToken = ISNULL( b.NonceToken, '' ),
                   @sIsReturnResult = ISNULL( b.IsReturnResult, 'N' )
            FROM   @BaseJsonDataTable b;
        END;

        --拆 pAgentPermission
        INSERT INTO #sPermissionChange (FunctionCode, RecStatus)
        SELECT FunctionCode.Value, 'A' AS RecStatus
        FROM   OPENJSON( @pAgentPermission ) AS FunctionCode;
    END;

    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        --checking
        BEGIN
            --OP#44724,能授權的用戶, 只可以身分是戶口/戶主/幕後老闆
            IF (   SELECT         COUNT( 1 )
                   FROM           RollsMary.dbo.mAgent m
                       INNER JOIN RollsMary.dbo.mAgent ac
                                  ON m.wAgentCode = ac.wAgentCode
                                 AND ac.wAgentCodeIn = @pAuthAgentCodeIn
                                 AND ac.wStatus <> 'T'
                                 AND ac.wType = 'AGENT'
                   WHERE          m.wAgentCodeIn = @pAgentCodeIn
                              AND m.wStatus <> 'T'
                              AND (m.wType = 'AGENT' OR m.wAuthIdentity IN ( 'OWNER', 'BOSS' ))) = 0
            BEGIN
                SET @pErrCode = 1151;
                SET @pErrMsg
                    = N'ONLY agent, owner or boss can give out auth, @pAgentCodeIn =' + @pAgentCodeIn
                      + ', @pAuthAgentCodeIn=' + @pAuthAgentCodeIn;
                RAISERROR( @pErrMsg, 16, 1 );
            END;
            IF (@pAuthProcessType = 'I' OR @pAuthProcessType = 'U')
            BEGIN
                -- OP#44724,同一戶口下, 同一電話號只可以做唯一一個 APP 授權設定
                BEGIN
                    SELECT @sAgentCodeIn_Authed = AgentCodeIn
                    FROM   dbo.SupremeAppAuthSettingDtl
                    WHERE  AppAuthAgentCodeIn = @pAuthAgentCodeIn
                       AND AppAuthDialCode = @pAuthDialCode
                       AND AppAuthTel = @pAuthTel
                       AND RecStatus = 'A'
                       AND NOT (AgentCodeIn = @pAgentCodeIn AND DialCode = @pDialCode AND Tel = @pTel); --skip same
                    IF (ISNULL( @sAgentCodeIn_Authed, '' ) <> '' AND @pAuthProcessType = 'I')
                    BEGIN
                        SET @pErrCode = 1150;
                        SELECT @pErrMsg
                            --= N'agent only can auth the same phone one time, AppAuthAgentCodeIn = ' + @pAuthAgentCodeIn
                            --  + N', AppAuthDialCode = ' + @pAuthDialCode + N', AppAuthTel = ' + @pAuthTel + ' already auth by';
                            = N'你需要授權的電話號已經由同一戶口的 ' + wCName + N' 做了設定'
                        FROM   RollsMary.dbo.mAgent
                        WHERE  wAgentCodeIn = @sAgentCodeIn_Authed;
                        RAISERROR( @pErrMsg, 16, 1 );
                    END;
                END;

                -- 授權用戶可以為這個電話號設定, 他自身已有的權限, 不包括 "轉帳" (由於轉帳會用到IVR, 這個單純有 APP Login 是不能實現的
                IF (   SELECT        COUNT( 1 )
                       FROM          #sPermissionChange c
                           LEFT JOIN dbo.SupremeAgentPermission p
                                     ON p.FunctionCode = c.FunctionCode AND p.RecStatus = 'A' AND p.RecType = 'AGENT'
                           LEFT JOIN dbo.SupremePermission sp
                                     ON sp.FunctionCode = p.FunctionCode
                       WHERE         p.AgentCodeIn = @pAgentCodeIn
                                 AND p.DialCode = @pDialCode
                                 AND p.Tel = @pTel
                                 AND c.RecStatus = 'A'
                                 AND (p.RecStatus IS NULL OR c.FunctionCode = 'Transfer')) > 0
                BEGIN
                    SET @pErrCode = 1152;
                    SET @pErrMsg
                        = N'should not give out extra permission, @pAgentCodeIn =' + @pAgentCodeIn
                          + N', @pAuthAgentCodeIn=' + @pAuthAgentCodeIn + N', the permission giving out = '
                          + @pAgentPermission;
                    RAISERROR( @pErrMsg, 16, 1 );
                END;

            END;
            --check record exist
            IF ((   SELECT COUNT( 1 )
                    FROM   dbo.SupremeAppAuthSettingDtl
                    WHERE  AppAuthAgentCodeIn = @pAuthAgentCodeIn
                       AND AppAuthDialCode = @pAuthDialCode
                       AND AppAuthTel = @pAuthTel
                       AND RecStatus = 'A'
                       AND (AgentCodeIn = @pAgentCodeIn AND DialCode = @pDialCode AND Tel = @pTel)) = 0
                 AND @pAuthProcessType <> 'I')
            BEGIN
                SET @pErrCode = 1153;
                SET @pErrMsg
                    = N'the agent auth not yet exist, AppAuthAgentCodeIn =' + @pAuthAgentCodeIn
                      + N', AppAuthDialCode = ' + @pAuthDialCode + N', AppAuthTel = ' + @pAuthTel + ', @pAgentCodeIn ='
                      + @pAgentCodeIn;
                RAISERROR( @pErrMsg, 16, 1 );
            END;
        END;
        -- handel appAuthSetting
        BEGIN
            SET @pJson = (   SELECT @pAuthAgentCodeIn AS AppAuthAgentCodeIn,
                                    @pAuthDialCode AS AppAuthDialCode,
                                    @pAuthTel AS AppAuthTel,
                                    @pAuthName AS AuthName,
                                    CASE WHEN @pAuthProcessType = 'D' THEN 'T' ELSE 'A' END AS RecStatus,
                                    CASE WHEN @pUpdBy IS NULL OR @pUpdBy = 0 THEN 1000000000 ELSE @pUpdBy END AS UpdBy,
                                    @sNow AS UpdDT,
                                    CASE WHEN @pAuthProcessType = 'D'
                                           OR (   SELECT COUNT( 1 )
                                                  FROM   dbo.SupremeAppAuthSetting aas
                                                  WHERE  aas.AppAuthAgentCodeIn = @pAuthAgentCodeIn
                                                     AND aas.AppAuthDialCode = @pAuthDialCode
                                                     AND aas.AppAuthTel = @pAuthTel) > 0 THEN 'U' ELSE 'I' END AS RecordState
                             FOR JSON PATH);
            EXEC spa.SetSupremeAppAuthSetting @pBaseJson = @pBaseJson_set,  -- nvarchar(max)
                                              @pJson = @pJson,              -- nvarchar(max)
                                              @pErrCode = @pErrCode OUTPUT, -- int
                                              @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)
            IF (@pErrCode <> 0)
            BEGIN
                RAISERROR( @pErrMsg, 16, 1 );
            END;
            SET @pJson = (   SELECT @pAuthAgentCodeIn AS AppAuthAgentCodeIn,
                                    @pAuthDialCode AS AppAuthDialCode,
                                    @pAuthTel AS AppAuthTel,
                                    @pAgentCodeIn AS AgentCodeIn,
                                    @pDialCode AS DialCode,
                                    @pTel AS Tel,
                                    CASE WHEN @pAuthProcessType = 'D' THEN 'T' ELSE 'A' END AS RecStatus,
                                    CASE WHEN @pUpdBy IS NULL OR @pUpdBy = 0 THEN 1000000000 ELSE @pUpdBy END AS UpdBy,
                                    @sNow AS UpdDT,
                                    CASE WHEN @pAuthProcessType = 'D'
                                           OR (   SELECT COUNT( 1 )
                                                  FROM   dbo.SupremeAppAuthSettingDtl aasd
                                                  WHERE  aasd.AppAuthAgentCodeIn = @pAuthAgentCodeIn
                                                     AND aasd.AppAuthDialCode = @pAuthDialCode
                                                     AND aasd.AppAuthTel = @pAuthTel
                                                     AND aasd.AgentCodeIn = @pAgentCodeIn
                                                     AND aasd.DialCode = @pDialCode
                                                     AND aasd.Tel = @pTel) > 0 THEN 'U' ELSE 'I' END AS RecordState
                             FOR JSON PATH);
            EXEC spa.SetSupremeAppAuthSettingDtl @pBaseJson = @pBaseJson_set,  -- nvarchar(max)
                                                 @pJson = @pJson,              -- nvarchar(max)
                                                 @pErrCode = @pErrCode OUTPUT, -- int
                                                 @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)
            IF (@pErrCode <> 0)
            BEGIN
                RAISERROR( @pErrMsg, 16, 1 );
            END;
        END;

        -- handle permissionDtl
        BEGIN
            SET @pJson = (   SELECT @pAuthAgentCodeIn AS AgentCodeIn,
                                    @pAuthDialCode AS DialCode,
                                    @pAuthTel AS Tel,
                                    'APPAUTH' AS RecType,
                                    @pAgentCodeIn AS RelateAgentCodeIn,
                                    CASE WHEN @pAuthProcessType = 'D' THEN 'T' ELSE 'A' END AS RecStatus,
                                    CASE WHEN (   SELECT COUNT( 1 )
                                                  FROM   dbo.SupremeAgentPermissionDtl apd --check history record exist
                                                  WHERE  apd.AgentCodeIn = @pAuthAgentCodeIn
                                                     AND apd.DialCode = @pAuthDialCode
                                                     AND apd.Tel = @pAuthTel
                                                     AND apd.RelateAgentCodeIn = @pAgentCodeIn
                                                     AND apd.RecType = 'APPAUTH') > 0 THEN 'U' ELSE 'I' END AS RecordState
                             FOR JSON PATH);
            IF (ISNULL( @pJson, '' ) = '')
            BEGIN
                SET @pErrCode = 1154;
                SET @pErrMsg
                    = N'no related permission can be set, @pAuthAgentCodeIn = ' + @pAuthAgentCodeIn
                      + N', AppAuthDialCode = ' + @pAuthDialCode + N', AppAuthTel = ' + @pAuthTel + ', @pAgentCodeIn ='
                      + @pAgentCodeIn + ', @pAgentPermission = ' + @pAgentPermission;
                RAISERROR( @pErrMsg, 16, 1 );
            END;
            EXEC spa.SetSupremeAgentPermissionDtl @pBaseJson = @pBaseJson_set,        -- nvarchar(max)
                                                  @pJson = @pJson,                    -- nvarchar(max)
                                                  @pResultJson = @pResultJson OUTPUT, -- nvarchar(max)
                                                  @pErrCode = @pErrCode OUTPUT,       -- int
                                                  @pErrMsg = @pErrMsg OUTPUT;         -- nvarchar(200)
            IF (@pErrCode <> 0)
            BEGIN
                RAISERROR( @pErrMsg, 16, 1 );
            END;


        END;
        -- handle permission
        BEGIN
            SET @pJson = (   SELECT        @pAuthAgentCodeIn AS AgentCodeIn,
                                           @pAuthDialCode AS DialCode,
                                           @pAuthTel AS Tel,
                                           ao.FunctionCode,
                                           'APPAUTH' AS RecType,
                                           CASE WHEN @pAuthProcessType = 'D' THEN 'T'
                                                WHEN c.RecStatus IS NOT NULL THEN c.RecStatus ELSE 'T' END AS RecStatus,
                                           CASE WHEN @pUpdBy IS NULL OR @pUpdBy = 0 THEN 1000000000 ELSE @pUpdBy END AS UpdBy,
                                           CASE WHEN @pAuthProcessType = 'D' OR authP.RecStatus IS NOT NULL THEN 'U' ELSE 'I' END AS RecordState
                             FROM          (   SELECT         op.FunctionCode, op.RecStatus
                                               FROM           dbo.SupremeAgentPermission op
                                                   INNER JOIN dbo.SupremePermission p
                                                              ON p.FunctionCode = op.FunctionCode
                                               WHERE          op.AgentCodeIn = @pAgentCodeIn
                                                          AND op.DialCode = @pDialCode
                                                          AND op.Tel = @pTel
                                                          AND op.RecType = 'AGENT'
                                                          AND op.RecStatus = 'A') AS ao --owner right
                                 LEFT JOIN #sPermissionChange c --skip those permission owner without
                                           ON c.FunctionCode = ao.FunctionCode
                                 LEFT JOIN dbo.SupremeAgentPermission authP --check history record exist
                                           ON authP.FunctionCode = ao.FunctionCode
                                          AND authP.AgentCodeIn = @pAuthAgentCodeIn
                                          AND authP.DialCode = @pAuthDialCode
                                          AND authP.Tel = @pAuthTel
                                          AND authP.RecType = 'APPAUTH'
                             FOR JSON PATH);
            IF (ISNULL( @pJson, '' ) = '')
            BEGIN
                SET @pErrCode = 1154;
                SET @pErrMsg
                    = N'no related permission can be set, @pAuthAgentCodeIn = ' + @pAuthAgentCodeIn
                      + N', AppAuthDialCode = ' + @pAuthDialCode + N', AppAuthTel = ' + @pAuthTel + ', @pAgentCodeIn ='
                      + @pAgentCodeIn + ', @pAgentPermission = ' + @pAgentPermission;
                RAISERROR( @pErrMsg, 16, 1 );
            END;
            EXEC spa.SetSupremeAgentPermission @pBaseJson = @pBaseJson_set,        -- nvarchar(max)
                                               @pJson = @pJson,                    -- nvarchar(max)
                                               @pResultJson = @pResultJson OUTPUT, -- nvarchar(max)
                                               @pErrCode = @pErrCode OUTPUT,       -- int
                                               @pErrMsg = @pErrMsg OUTPUT;         -- nvarchar(200)
            IF (@pErrCode <> 0)
            BEGIN
                RAISERROR( @pErrMsg, 16, 1 );
            END;

        END;

        Result:
        SET @pResultJson = (   SELECT AgentCodeIn, DialCode, Tel, FunctionCode, RecType, RecStatus
                               FROM   dbo.SupremeAgentPermission
                               WHERE  AgentCodeIn = @pAuthAgentCodeIn
                                  AND DialCode = @pAuthDialCode
                                  AND Tel = @pAuthTel
                                  AND RecType = 'APPAUTH'
                               FOR JSON PATH);

        --IF (@sIsReturnResult = 'Y')
        BEGIN
            SELECT AgentCodeIn, DialCode, Tel, FunctionCode, RecType, RecStatus
            FROM   dbo.SupremeAgentPermission
            WHERE  AgentCodeIn = @pAuthAgentCodeIn
               AND DialCode = @pAuthDialCode
               AND Tel = @pAuthTel
               AND RecType = 'APPAUTH';
        END;

        IF @sBeginTranCount = 0 AND @@trancount > 0
        BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;

    END TRY
    BEGIN CATCH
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

            --Write Log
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

    IF OBJECT_ID( 'tempdb..#BaseJsonDataTable' ) IS NOT NULL
        DROP TABLE #BaseJsonDataTable;

    IF OBJECT_ID( 'tempdb..#sPermissionChange' ) IS NOT NULL
        DROP TABLE #sPermissionChange;

END;
GO
