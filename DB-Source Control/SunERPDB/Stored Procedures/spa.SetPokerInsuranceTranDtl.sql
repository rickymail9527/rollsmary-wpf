SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPokerInsuranceTranDtl]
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
	--DECLARE @dbml AS TABLE(
	--	RowID bigint
	--)
	--SELECT * FROM  @dbml
	--RETURN 

    DECLARE @sThisTableName VARCHAR(50) = 'PokerInsuranceTranDtl', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now();
    
    DECLARE @vDataSet_SetPokerInsuranceTranDtl TABLE
    (
        RowNum          BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID           BIGINT,
        PokerInsTranRID BIGINT,
        AgentCodeIn     VARCHAR(14),
        RecType         VARCHAR(10),
        InsuranceAmt    NUMERIC(18, 4),
        InsuranceRate   NUMERIC(12, 6),
		Outs            INT,
        RecStatus       CHAR(1),
		RecStage		VARCHAR(10),
        Amount          NUMERIC(18, 4),
        UpdBy           BIGINT,
        UpdDT           DATETIME2(7),
        CardDetail      NVARCHAR,
        CrtBy           BIGINT,
        CrtTimestamp    DATETIME2(7),
        RecordState     VARCHAR(1)
    );

	/*CREATE TABLE #temp_Outs(
	Outs INT,
	InsuranceRate numeric(12,6)
	)*/
	
    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    INSERT INTO @vDataSet_SetPokerInsuranceTranDtl
    (
        RowID,
        PokerInsTranRID,
        AgentCodeIn,
        RecType,
        InsuranceAmt,
        InsuranceRate,
		Outs,
        RecStatus,
		RecStage,
        Amount,
        UpdBy,
        UpdDT,
        CardDetail,
        CrtBy,
        CrtTimestamp,
        RecordState
    )
    SELECT T.tmp.value('@RowID', 'BIGINT')                 AS RowID,
           T.tmp.value('@PokerInsTranRID', 'BIGINT')       AS PokerInsTranRID,
           T.tmp.value('@AgentCodeIn', 'VARCHAR(14)')      AS AgentCodeIn,
           T.tmp.value('@RecType', 'VARCHAR(10)')          AS RecType,
           T.tmp.value('@InsuranceAmt', 'NUMERIC(18, 4)')  AS InsuranceAmt,
           T.tmp.value('@InsuranceRate', 'NUMERIC(12, 6)') AS InsuranceRate,
		   T.tmp.value('@Outs', 'INT')					   AS Outs,
           T.tmp.value('@RecStatus', 'VARCHAR(10)')        AS RecStatus,
		   T.tmp.value('@RecStage', 'VARCHAR(10)')         AS RecStage,
           T.tmp.value('@Amount', 'NUMERIC(18, 4)')        AS Amount,
           T.tmp.value('@UpdBy', 'BIGINT')                 AS UpdBy,
           T.tmp.value('@UpdDT', 'DATETIME2(7)')           AS UpdDT,
           T.tmp.value('@CardDetail', 'NVARCHAR')          AS CardDetail,
           T.tmp.value('@CrtBy', 'BIGINT')                 AS CrtBy,
           T.tmp.value('@CrtTimestamp', 'DATETIME2(7)')    AS CrtTimestamp,
           T.tmp.value('@RecordState', 'VARCHAR(1)')       AS RecordState
    FROM @pXML.nodes('/DataSet/Record') AS T(tmp)
    WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;


    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;			

        SET @sLoopStart = 1;
        WHILE (@sLoopStart <=
              (
                  SELECT COUNT(*) FROM @vDataSet_SetPokerInsuranceTranDtl
              )
              )
        BEGIN

            IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerInsuranceTranDtl
                WHERE RowNum = @sLoopStart
            ) = 'I'
            BEGIN

                EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

                INSERT INTO dbo.PokerInsuranceTranDtl
                (
                    RowID,
                    PokerInsTranRID,
                    AgentCodeIn,
                    RecType,
                    InsuranceAmt,
                    InsuranceRate,
					Outs,
                    RecStatus,
					RecStage,
                    Amount,
                    UpdBy,
                    UpdDT,
                    CardDetail,
                    CrtBy,
                    CrtTimestamp
                )
                SELECT @sRowID,
                       PokerInsTranRID,
                       AgentCodeIn,
                       RecType,
                       InsuranceAmt,
                       InsuranceRate,
					   Outs,
                       RecStatus,
					   RecStage,
                       Amount,
                       UpdBy,
                       @sNow AS UpdDT,
                       CardDetail,
					   CrtBy,
					   @sNow AS CrtTimestamp
                FROM @vDataSet_SetPokerInsuranceTranDtl tmp
                WHERE RowNum = @sLoopStart;

                UPDATE @vDataSet_SetPokerInsuranceTranDtl
                SET RowID = @sRowID
                WHERE RowNum = @sLoopStart;
            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerInsuranceTranDtl
                WHERE RowNum = @sLoopStart
            ) = 'U'
            BEGIN

                UPDATE pn
                SET pn.PokerInsTranRID = tmp.PokerInsTranRID,
                    pn.AgentCodeIn = tmp.AgentCodeIn,
                    pn.RecType = tmp.RecType,
                    pn.InsuranceAmt = tmp.InsuranceAmt,
                    pn.InsuranceRate = tmp.InsuranceRate,
					pn.Outs = tmp.Outs,
                    pn.RecStatus = tmp.RecStatus,
					pn.RecStage = tmp.RecStage,
                    pn.Amount = tmp.Amount,
                    pn.UpdBy = tmp.UpdBy,
                    pn.UpdDT = @sNow,
                    pn.CardDetail = tmp.CardDetail
                FROM dbo.PokerInsuranceTranDtl                AS pn
                INNER JOIN @vDataSet_SetPokerInsuranceTranDtl AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pn.RowID = tmp.RowID;

            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerInsuranceTranDtl
                WHERE RowNum = @sLoopStart
            ) = 'D'
            BEGIN
                SET @pErrCode = 1;
                RAISERROR('Deleted operation is not allowed', 16, 1);
            END;

			/*
			SELECT pitd.PokerInsTranRID, SUM(pitd.Amount) AS TotAmount
			INTO #tmpSysBalInsTran
			FROM @vDataSet_SetPokerInsuranceTranDtl ds 
			INNER JOIN dbo.PokerInsuranceTranDtl pitd WITH (NOLOCK) ON pitd.PokerInsTranRID = ds.PokerInsTranRID AND pitd.RecStatus = 'T' AND pitd.RecType = 'INSURANCE'
			GROUP BY pitd.PokerInsTranRID
			
			
			
			UPDATE pit SET 
				pit.SysBalChipAmt = pit.CapitalChipAmt + sbit.TotAmount
			FROM #tmpSysBalInsTran sbit
			INNER JOIN dbo.PokerInsuranceTran pit WITH (NOLOCK) ON pit.RowID = sbit.PokerInsTranRID
			WHERE pit.SysBalChipAmt <> sbit.TotAmount
			*/
            SET @sLoopStart = @sLoopStart + 1;

        END;

        -- Return RowID affected
     SELECT
              	RowID = RowID
        FROM
              	@vDataSet_SetPokerInsuranceTranDtl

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
