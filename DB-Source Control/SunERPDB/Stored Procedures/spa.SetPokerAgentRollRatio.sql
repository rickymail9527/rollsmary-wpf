SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPokerAgentRollRatio]
    @pXML        XML,
    @pMainCompNo INT,
    @pTestMode   INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken VARCHAR(64),
    @pErrCode    INT           = 0 OUTPUT,
    @pErrMsg     NVARCHAR(200) OUTPUT
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;
    DECLARE @sThisTableName VARCHAR(50) = 'PokerAgentRollRatio', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now();

    DECLARE @vDataSet_SetPokerAgentRollRatio TABLE
    (
        RowNum            BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID             BIGINT,
        PokerAgentRollRID BIGINT,
        RollTypeCode      VARCHAR(5),
        RollKey           NUMERIC(18, 4),
        Ratio             NUMERIC(12, 6),
        RecordState       VARCHAR(1)
    );

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    INSERT INTO @vDataSet_SetPokerAgentRollRatio
    (
        RowID,
        PokerAgentRollRID,
        RollTypeCode,
        RollKey,
        Ratio,
        RecordState
    )
    SELECT T.tmp.value('@RowID', 'bigint')             AS RowID,
           T.tmp.value('@PokerAgentRollRID', 'bigint') AS PokerAgentRollRID,
           T.tmp.value('@RollTypeCode', 'varchar(5)')  AS RollTypeCode,
           T.tmp.value('@RollKey', 'NUMERIC(18, 4)')   AS RollKey,
           T.tmp.value('@Ratio', 'NUMERIC(12, 6)')     AS Ratio,
           T.tmp.value('@RecordState', 'VARCHAR(1)')   AS RecordState
    FROM @pXML.nodes('/DataSet/Record') AS T(tmp)
    WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;


    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        --SELECT * FROM @vDataSet_SetPokerAgentRollRatio

        SET @sLoopStart = 1;
        WHILE (@sLoopStart <=
              (
                  SELECT COUNT(*) FROM @vDataSet_SetPokerAgentRollRatio
              )
              )
        BEGIN

            IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerAgentRollRatio
                WHERE RowNum = @sLoopStart
            ) = 'I'
            BEGIN

                EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

                INSERT INTO dbo.PokerAgentRollRatio
                (
                    RowID,
                    PokerAgentRollRID,
                    RollTypeCode,
                    RollKey,
                    Ratio
                )
                SELECT @sRowID,
                       ptc.PokerAgentRollRID,
                       ptc.RollTypeCode,
                       ptc.RollKey,
                       ptc.Ratio
                FROM @vDataSet_SetPokerAgentRollRatio AS ptc
                WHERE ptc.RowNum = @sLoopStart;

                UPDATE @vDataSet_SetPokerAgentRollRatio
                SET RowID = @sRowID
                WHERE RowNum = @sLoopStart;
            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerAgentRollRatio
                WHERE RowNum = @sLoopStart
            ) = 'U'
            BEGIN

                UPDATE pn
                SET pn.PokerAgentRollRID = tmp.PokerAgentRollRID,
                    pn.RollTypeCode = tmp.RollTypeCode,
                    pn.RollKey = tmp.RollKey,
                    pn.Ratio = tmp.Ratio
                FROM dbo.PokerAgentRollRatio                AS pn
                INNER JOIN @vDataSet_SetPokerAgentRollRatio AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pn.RowID = tmp.RowID;

            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerAgentRollRatio
                WHERE RowNum = @sLoopStart
            ) = 'D'
            BEGIN
                SET @pErrCode = 1;
                RAISERROR('Deleted operation is not allowed', 16, 1);
            END;

            SET @sLoopStart = @sLoopStart + 1;

        END;

        -- Return RowID affected
        --SELECT
        --      	RowID = RowID
        --      FROM
        --      	@vDataSet_SetPokerAgentRollRatio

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
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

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



END;








GO
