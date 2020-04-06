SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO





CREATE PROCEDURE [arch].[ExecuteArchSQL]
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET ANSI_WARNINGS OFF;

    DECLARE @sBeginTranCount INT = 0,
            @sRowID BIGINT,
            @sDatabase VARCHAR(50),
            @sSchema VARCHAR(10),
            @sTable VARCHAR(50),
            @sArchDate DATETIME2,
            @sDuration INT,
            @sCurrentExecutionDateTime DATETIME2,
            @sNextExecutionDateTime DATETIME2,
            @sStatus CHAR(1),
            @sErrCode INT,
            @sErrMsg NVARCHAR(200),
            @sCurrentDateTime DATETIME2,
            @sSqlStr NVARCHAR(MAX);

    DECLARE @sDBSuffix VARCHAR(10) = '_Y',
            @sSPPrefix VARCHAR(20) = 'ExecuteArch',
            @sSPSchema VARCHAR(10) = 'arch';

    SET @sCurrentDateTime = RollsMary.dbo.fnUTC8Now();
    SET @sSqlStr = N'';

    -- Insert statements for procedure here

    DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT eat.RowID,
           eat.wDatabase,
           eat.wSchema,
           eat.wTable,
           eat.wArchDate,
           eat.wDuration,
           eat.wCurrentExecutionDateTime,
           eat.wNextExecutionDateTime,
           eat.wStatus
    FROM RollsMary.dbo.eArchTable eat
    WHERE wNextExecutionDateTime <= @sCurrentDateTime
          AND eat.wStatus = 'A'
    ORDER BY eat.RowID;

    BEGIN TRAN;

    OPEN vRecCursor;
    FETCH NEXT FROM vRecCursor
    INTO @sRowID,
         @sDatabase,
         @sSchema,
         @sTable,
         @sArchDate,
         @sDuration,
         @sCurrentExecutionDateTime,
         @sNextExecutionDateTime,
         @sStatus;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        -- RollsMary table exists
        -- RollsMaryArch table exists
        -- RollsMary arch.ExecuteArch<Table Name> SP exists
        IF OBJECT_ID(CONCAT(@sDatabase, '.', @sSchema, '.', @sTable)) IS NOT NULL
           AND OBJECT_ID(CONCAT(@sDatabase + @sDBSuffix, '.', @sSchema, '.', @sTable)) IS NOT NULL
           AND OBJECT_ID(CONCAT(@sDatabase, '.', @sSPSchema, '.', @sSPPrefix + SUBSTRING(@sTable, 2, LEN(@sTable)))) IS NOT NULL
        BEGIN
            SET @sArchDate = DATEADD(DAY, @sDuration, @sArchDate);
            SET @sSqlStr
                = N'EXEC ' + @sDatabase + N'.' + @sSPSchema + N'.' + @sSPPrefix + SUBSTRING(@sTable, 2, LEN(@sTable))
                  + N' ' + N'@pCutOffDate=''' + FORMAT(CONVERT(DATETIME2, @sArchDate), 'yyyy-MM-dd HH:mm:ss')
                  + N''', @pErrCode=@pErrCode OUTPUT, @pErrMsg=@pErrMsg OUTPUT';

            --PRINT @sSqlStr;

            EXEC sp_executesql @sSqlStr,
                               N'@pErrCode INT OUTPUT, @pErrMsg NVARCHAR(200) OUTPUT',
                               @pErrCode = @sErrCode OUTPUT,
                               @pErrMsg = @sErrMsg OUTPUT;

            --IF @sBeginTranCount = 0
            --BEGIN
            --    BEGIN TRAN;
            --END;

            IF (@sErrCode = 0)
               OR (@sErrCode IS NULL)
            BEGIN
                UPDATE RollsMary.dbo.eArchTable
                SET wArchDate = @sArchDate,
                    wCurrentExecutionDateTime = @sNextExecutionDateTime,
                    wNextExecutionDateTime = DATEADD(DAY, @sDuration, @sNextExecutionDateTime)
                WHERE RowID = @sRowID;
            END;
            ELSE
            BEGIN
                INSERT INTO RollsMary.dbo.eArchTableLog
                (
                    wRefRID,
                    wDateTime,
                    wMsg
                )
                VALUES
                (   @sRowID,           -- wRefRID - bigint
                    @sCurrentDateTime, -- wDateTime - datetime2(7)
                    @sErrMsg           -- wMsg - nvarchar(max)
                    );
            END;

        --IF @sBeginTranCount = 0
        --   AND @@trancount > 0
        --BEGIN
        --    COMMIT;
        --END;
        END;

        FETCH NEXT FROM vRecCursor
        INTO @sRowID,
             @sDatabase,
             @sSchema,
             @sTable,
             @sArchDate,
             @sDuration,
             @sCurrentExecutionDateTime,
             @sNextExecutionDateTime,
             @sStatus;
    END;

    CLOSE vRecCursor;
    DEALLOCATE vRecCursor;

    ROLLBACK;
END;






GO
