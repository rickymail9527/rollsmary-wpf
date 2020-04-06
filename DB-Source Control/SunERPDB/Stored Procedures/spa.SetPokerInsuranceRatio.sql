SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPokerInsuranceRatio]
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
    DECLARE @sThisTableName VARCHAR(50) = 'PokerInsuranceRatio', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now();

    DECLARE @vDataSet_SetPokerInsuranceRatio TABLE
    (
        RowNum          BIGINT IDENTITY(1, 1) PRIMARY KEY,
        PokerInsTranRID BIGINT,
        AgentCodeIn     VARCHAR(14),
        Ratio           NUMERIC(12, 6),
        UpdBy           BIGINT,
        UpdDT           DATETIME2(7),
		CrtBy				BIGINT,
		CrtTimestamp	DATETIME2(7),
        RecordState     VARCHAR(1)
    );

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

	INSERT INTO @vDataSet_SetPokerInsuranceRatio
	(
		PokerInsTranRID,
		AgentCodeIn,
		Ratio,
		UpdBy,
		UpdDT,
		CrtBy,
		CrtTimestamp,
		RecordState
	)
	SELECT T.tmp.value('@PokerInsTranRID', 'BIGINT')    AS PokerInsTranRID,
		   T.tmp.value('@AgentCodeIn', 'VARCHAR(14)')   AS AgentCodeIn,
		   T.tmp.value('@Ratio', 'NUMERIC(12, 6)')      AS Ratio,
		   T.tmp.value('@UpdBy', 'BIGINT')              AS UpdBy,
		   T.tmp.value('@UpdDT', 'DATETIME2(7)')        AS UpdDT,
		   T.tmp.value('@CrtBy', 'BIGINT')                AS CrtBy,
		   T.tmp.value('@CrtTimestamp', 'DATETIME2(7)') AS CrtTimestamp,
		   T.tmp.value('@RecordState', 'VARCHAR(1)')    AS RecordState
	FROM @pXML.nodes('/DataSet/Record') AS T(tmp);


    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sLoopStart = 1;
        WHILE (@sLoopStart <=
              (
                  SELECT COUNT(*) FROM @vDataSet_SetPokerInsuranceRatio
              )
              )
        BEGIN

            IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerInsuranceRatio
                WHERE RowNum = @sLoopStart
            ) = 'I'
            BEGIN

                INSERT INTO dbo.PokerInsuranceRatio
                (
                    PokerInsTranRID,
                    AgentCodeIn,
                    Ratio,
                    UpdBy,
                    UpdDT,
                    CrtBy,
                    CrtTimestamp
                )
                SELECT PokerInsTranRID,
                       AgentCodeIn,
                       Ratio,
                       UpdBy,
                       @sNow AS UpdDT,
					   CrtBy,
					   @sNow AS CrtTimestamp
                FROM @vDataSet_SetPokerInsuranceRatio
                WHERE RowNum = @sLoopStart;

            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerInsuranceRatio
                WHERE RowNum = @sLoopStart
            ) = 'U'
            BEGIN

                UPDATE pn
                SET pn.Ratio = tmp.Ratio,
                    pn.UpdBy = tmp.UpdBy,
                    pn.UpdDT = @sNow
                FROM dbo.PokerInsuranceRatio                AS pn
                INNER JOIN @vDataSet_SetPokerInsuranceRatio AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pn.PokerInsTranRID = tmp.PokerInsTranRID
                       AND pn.AgentCodeIn = tmp.AgentCodeIn;

            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerInsuranceRatio
                WHERE RowNum = @sLoopStart
            ) = 'D'
            BEGIN
				DELETE pir
				FROM @vDataSet_SetPokerInsuranceRatio ds
				INNER JOIN dbo.PokerInsuranceRatio AS pir ON pir.PokerInsTranRID = ds.PokerInsTranRID AND pir.AgentCodeIn = ds.AgentCodeIn
				WHERE RowNum = @sLoopStart
            END;

            SET @sLoopStart = @sLoopStart + 1;

        END;

        -- Return RowID affected
        --SELECT
        --      	RowID = RowID
        --      FROM
        --      	@vDataSet_SetPokerInsuranceRatio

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
