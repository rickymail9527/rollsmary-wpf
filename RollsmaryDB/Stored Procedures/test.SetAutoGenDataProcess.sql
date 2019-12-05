SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	exec [qa].[SetAutoGenDataProcess] 'INSERT_AGENT_LEVEL_1TO2'
	exec [qa].[SetAutoGenDataProcess] 'INSERT_AGENT_LEVEL_3'
	exec [qa].[SetAutoGenDataProcess] 'DELETE_AGENT_LINE'
	
*/
CREATE  PROCEDURE [test].[SetAutoGenDataProcess]
    (
        @pType AS VARCHAR(100) = NULL,
		@pSkipBeginTran VARCHAR(1)      ='N'
    )
AS
    SET NOCOUNT ON;

    DECLARE @sSetRowIDList TABLE
        (
            RowID BIGINT PRIMARY KEY NOT NULL
        );

    DECLARE @sRowIDList TABLE
        (
            RowID BIGINT PRIMARY KEY NOT NULL
        );

    DECLARE
        @sBeginTranCount INT = 0,
        @sLoopStart      INT = 1,
        @sSpName         VARCHAR(100),
        @sSpParam        NVARCHAR(MAX),
        @sSqlStr         NVARCHAR(MAX),
        @sReturn_Value   INT;


    SELECT
        wRowNum = ROW_NUMBER() OVER (ORDER BY
                                         l.RowID
                                    ),
        l.RowID,
        l.wType,
        l.wProcedureName,
        l.wParam
    INTO
        #ToDoList
    FROM
        qa.mAutoGenData AS l
    WHERE
        l.wStatus = 'A'
        AND l.wProcedureName <> ''
        AND l.wType = @pType
    ORDER BY
        l.wSeq;

    SET @sBeginTranCount = @@trancount;

    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF (@sBeginTranCount = 0 AND @pSkipBeginTran='N')
            BEGIN
                BEGIN TRAN;
            END;

        WHILE (@sLoopStart <=
                  (
                      SELECT
                          COUNT(*)
                      FROM
                          #ToDoList
                  )
              )
            BEGIN
                SELECT
                    @sSpName  = tdl.wProcedureName,
                    @sSpParam = tdl.wParam
                FROM
                    #ToDoList AS tdl
                WHERE
                    tdl.wRowNum = @sLoopStart;

                SET @sSqlStr = N'EXEC ' + @sSpName + N' ' + @sSpParam;
                
				SELECT @sSqlStr;

				EXEC @sReturn_Value = sp_executesql  @sSqlStr;

                IF @sReturn_Value <> 0
                    BEGIN
                        RAISERROR('Error', 16, 1);
                    END;

                SET @sLoopStart = @sLoopStart + 1;
            END;

        IF @sBeginTranCount = 0
           AND @@trancount > 0 AND @pSkipBeginTran='N'
            BEGIN
                COMMIT;
            END;

    END TRY
    BEGIN CATCH
        DECLARE
            @sErrorNum          INT,
            @sCatchErrorMessage NVARCHAR(4000),
            @xstate             INT,
            @sProcedureName     VARCHAR(100),
            @sRtnCodeLog        INT,
            @sErrMessageLog     NVARCHAR(4000);

        SELECT
            @sErrorNum          = ERROR_NUMBER(),
            @sCatchErrorMessage = ERROR_MESSAGE(),
            @xstate             = XACT_STATE(),
            @sProcedureName     = OBJECT_NAME(@@PROCID);

        
        IF @sBeginTranCount = 0
           AND
               (
                   @xstate = 1
                   OR @xstate = -1
               ) AND @pSkipBeginTran='N'
            BEGIN
                -- transaction created within this sp
                ROLLBACK;
            END;

    END CATCH;

    IF OBJECT_ID('#ToDoList') IS NOT NULL
        DROP TABLE #ToDoList;


GO
