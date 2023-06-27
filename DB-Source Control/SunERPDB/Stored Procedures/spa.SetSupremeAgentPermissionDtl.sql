SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSupremeAgentPermissionDtl]
    /*
	Description:
	************
	This SP is used to insert or update dbo.SupremeAgentPermissionDtl

	Remarks: 
	********
	

	*/
    @pBaseJson   NVARCHAR(MAX),
    @pJson       NVARCHAR(MAX),
    @pResultJson NVARCHAR(MAX) OUTPUT,
    @pErrCode    INT           = 0 OUTPUT,
    @pErrMsg     NVARCHAR(200) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;


    DECLARE @sBeginTranCount    INT          = 0,
            @sThisTableName     VARCHAR(50)  = 'SupremeAgentPermissionDtl',
            @sUpdDT             DATETIME2(7) = dbo.fnUTC8Now(),
            @sIsReturnResult    CHAR(1),
            @sMainCompNo        INT          = 95,
            @sLoopStart         INT          = 1,
            @sAgentCodeIn       VARCHAR(14),
            @sDialCode          VARCHAR(5),
            @sTel               VARCHAR(50),
            @sRecType           VARCHAR(20),
            @sRelateAgentCodeIn VARCHAR(14),
            @sTestMode          INT          = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
            @sNonceToken        VARCHAR(64);



    DECLARE @BaseJsonDataTable TABLE
    (
        TestMode       INT,
        NonceToken     VARCHAR(64),
        IsReturnResult CHAR(1)
    );

    DECLARE @vDataSet_SetSupremeAgentPermissionDtl TABLE
    (
        wRowNum           BIGINT IDENTITY(1, 1) PRIMARY KEY,
        AgentCodeIn       VARCHAR(14),
        DialCode          VARCHAR(5),
        Tel               VARCHAR(50),
        RecType           VARCHAR(20),
        RelateAgentCodeIn VARCHAR(14),
        RecStatus         CHAR(1),
        RecordState       VARCHAR(1)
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



    INSERT INTO @vDataSet_SetSupremeAgentPermissionDtl (AgentCodeIn, DialCode, Tel, RecType, RelateAgentCodeIn,
                                                        RecStatus, RecordState)
    SELECT AgentCodeIn, DialCode, Tel, RecType, RelateAgentCodeIn, RecStatus, RecordState
    FROM
           OPENJSON( @pJson )
               WITH (AgentCodeIn VARCHAR( 14 ) '$.AgentCodeIn',
                     DialCode VARCHAR( 5 ) '$.DialCode',
                     Tel VARCHAR( 50 ) '$.Tel',
                     RecType VARCHAR( 50 ) '$.RecType',
                     RelateAgentCodeIn VARCHAR( 14 ) '$.RelateAgentCodeIn',
                     RecStatus CHAR( 1 ) '$.RecStatus',
                     RecordState VARCHAR( 1 ) '$.RecordState');


    SET @sBeginTranCount = @@TRANCOUNT;
    SELECT @pErrCode = 0, @pErrMsg = N'';


    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        -- loop here
        SET @sLoopStart = 1;
        WHILE (@sLoopStart <= (SELECT COUNT( * )FROM @vDataSet_SetSupremeAgentPermissionDtl))
        BEGIN
            SELECT @sAgentCodeIn = dtl.AgentCodeIn,
                   @sDialCode = dtl.DialCode,
                   @sTel = dtl.Tel,
                   @sRecType = dtl.RecType,
                   @sRelateAgentCodeIn = dtl.RelateAgentCodeIn
            FROM   @vDataSet_SetSupremeAgentPermissionDtl dtl
            WHERE  wRowNum = @sLoopStart;


            ---- OP#44724, 授權的用戶, 只可以身分是戶口/戶主/幕後老闆
            --IF (@sRecType = 'APPAUTH')
            --BEGIN
            --    IF (   SELECT COUNT( 1 )
            --           FROM   RollsMary.dbo.mAgent
            --           WHERE  wAgentCodeIn = @sAgentCodeIn
            --              AND (wType = 'AGENT' OR (wType = 'AUTH' AND wAuthIdentity IN ( 'OWNER', 'BOSS' )))) = 0
            --    BEGIN
            --        SET @pErrCode = 1134;
            --        SET @pErrMsg
            --            = N'AuthAgent only can be 是戶口/戶主/幕後老闆: @sAgentCodeIn=' + ISNULL( @sAgentCodeIn, 'NULL' )
            --              + N'; @sDialCode=' + ISNULL( @sDialCode, 'NULL' ) + N'; @sTel=' + ISNULL( @sTel, 'NULL' ); -- 現有 errormsg 暫時跟舊LOGIC -- N'輸入的權限不存在';
            --        RAISERROR( @pErrMsg, 16, 1 );
            --    END;
            --END;

            IF (   SELECT RecordState
                   FROM   @vDataSet_SetSupremeAgentPermissionDtl
                   WHERE  wRowNum = @sLoopStart) = 'I'
            BEGIN

                INSERT INTO dbo.SupremeAgentPermissionDtl (AgentCodeIn, DialCode, Tel, RecType, RelateAgentCodeIn,
                                                           CrtTimestamp, RecStatus, UpdDT)
                SELECT AgentCodeIn,
                       DialCode,
                       Tel,
                       RecType,
                       RelateAgentCodeIn,
                       @sUpdDT AS CrtTimestamp,
                       RecStatus,
                       @sUpdDT AS UpdDT
                FROM   @vDataSet_SetSupremeAgentPermissionDtl
                WHERE  wRowNum = @sLoopStart;

            END;
            ELSE IF (   SELECT RecordState
                        FROM   @vDataSet_SetSupremeAgentPermissionDtl
                        WHERE  wRowNum = @sLoopStart) = 'U'
            BEGIN

                UPDATE         tc
                SET            RecStatus = tmp.RecStatus, UpdDT = @sUpdDT
                FROM           dbo.SupremeAgentPermissionDtl tc
                    INNER JOIN @vDataSet_SetSupremeAgentPermissionDtl tmp
                               ON tmp.AgentCodeIn = tc.AgentCodeIn
                              AND tmp.DialCode = tc.DialCode
                              AND tmp.Tel = tc.Tel
                              AND tmp.RelateAgentCodeIn = tc.RelateAgentCodeIn
                WHERE          tmp.wRowNum = @sLoopStart;

            END;
            ELSE IF (   SELECT RecordState
                        FROM   @vDataSet_SetSupremeAgentPermissionDtl
                        WHERE  wRowNum = @sLoopStart) = 'D'
            BEGIN

                SET @pErrCode = 1;
                RAISERROR( 'Deleted operation is not allowed', 16, 1 );
            END;

            SET @sLoopStart = @sLoopStart + 1;

        END;


        SET @pResultJson = (   SELECT AgentCodeIn, DialCode, Tel, RecType, RelateAgentCodeIn
                               FROM   @vDataSet_SetSupremeAgentPermissionDtl
                               FOR JSON PATH);
        -- Return RowID affected
        IF (@sIsReturnResult = 'Y')
        BEGIN
            SELECT AgentCodeIn, DialCode, Tel, RecType, RelateAgentCodeIn
            FROM   @vDataSet_SetSupremeAgentPermissionDtl;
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

END;
GO
