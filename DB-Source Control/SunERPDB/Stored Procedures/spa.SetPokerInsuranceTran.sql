SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPokerInsuranceTran]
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
	--DBML
    SET NOCOUNT ON;
	/*DECLARE @result TABLE(
			RowID BIGINT
		)
		 SELECT * FROM @result 
		 RETURN;--*/
    DECLARE @sThisTableName VARCHAR(50) = 'PokerInsuranceTran', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now();

	DECLARE @vDataSet_SetPokerInsuranceTran TABLE
	(
		RowNum            BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID BIGINT,
		PokerTranRID BIGINT,
		PokerTranRefNo VARCHAR(20),
		SeqNo INT,
		CapitalChipAmt NUMERIC(18, 4),
		SysBalChipAmt NUMERIC(18,4),
		BalChipAmt NUMERIC(18, 4),
		WinLossAmt NUMERIC(18, 4),
		StartDT DATETIME2(7),
		EndDT DATETIME2(7),
		RecStatus CHAR(1),
		UpdBy BIGINT,
		UpdDT DATETIME2(7),
		CrtBy BIGINT,
		CrtTimestamp DATETIME2(7),
		RecordState       VARCHAR(1)
	);

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

	INSERT INTO @vDataSet_SetPokerInsuranceTran
	(
	    RowID,
	    PokerTranRID,
	    PokerTranRefNo,
	    SeqNo,
	    CapitalChipAmt,
		SysBalChipAmt,
	    BalChipAmt,
	    WinLossAmt,
	    StartDT,
	    EndDT,
	    RecStatus,
	    UpdBy,
	    UpdDT,
	    CrtBy,
	    CrtTimestamp,
	    RecordState
	)
	SELECT T.tmp.value('@RowID', 'BIGINT')                  AS RowID,
		   T.tmp.value('@PokerTranRID', 'BIGINT')           AS PokerTranRID,
		   T.tmp.value('@PokerTranRefNo', 'VARCHAR(20)')    AS PokerTranRefNo,
		   T.tmp.value('@SeqNo', 'INT')                     AS SeqNo,
		   T.tmp.value('@CapitalChipAmt', 'NUMERIC(18, 4)') AS CapitalChipAmt,
		   T.tmp.value('@SysBalChipAmt', 'NUMERIC(18, 4)') AS SysBalChipAmt,
		   T.tmp.value('@BalChipAmt', 'NUMERIC(18, 4)')     AS BalChipAmt,
		   T.tmp.value('@WinLossAmt', 'NUMERIC(18, 4)')     AS WinLossAmt,
		   T.tmp.value('@StartDT', 'DATETIME2(7)')    AS StartDateTime,
		   T.tmp.value('@EndDT', 'DATETIME2(7)')      AS EndDateTime,
		   T.tmp.value('@RecStatus', 'cHAR(1)')         AS RecStatus,
		   T.tmp.value('@UpdBy', 'BIGINT')                  AS UpdBy,
		   T.tmp.value('@UpdDT', 'DATETIME2(7)')            AS UpdDT,
		   T.tmp.value('@CrtBy', 'BIGINT')                  AS CrtBy,
		   T.tmp.value('@CrtTimestamp', 'DATETIME2(7)')     AS CrtTimestamp,
		   T.tmp.value('@RecordState', 'VARCHAR(1)')        AS RecordState
	FROM @pXML.nodes('/DataSet/Record') AS T(tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;


    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sLoopStart = 1;
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPokerInsuranceTran))
        BEGIN

            IF
            (
                SELECT RecordState FROM @vDataSet_SetPokerInsuranceTran WHERE RowNum = @sLoopStart
            ) = 'I'
            BEGIN

                EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

                INSERT INTO dbo.PokerInsuranceTran
                (
                    RowID,
                    PokerTranRID,
                    PokerTranRefNo,
                    SeqNo,
                    CapitalChipAmt,
					SysBalChipAmt,
                    BalChipAmt,
                    WinLossAmt,
                    StartDT,
                    EndDT,
                    RecStatus,
                    UpdBy,
                    UpdDT,
					CrtBy,
					CrtTimestamp
                )
                SELECT @sRowID,
                       PokerTranRID,
                       PokerTranRefNo,
                       SeqNo,
                       CapitalChipAmt,
					   SysBalChipAmt,
                       BalChipAmt,
                       WinLossAmt,
                       StartDT,
                       EndDT,
                       RecStatus,
                       UpdBy,
                       @sNow AS UpdDT,
					   CrtBy,
					   @sNow AS CrtTimestamp
                FROM @vDataSet_SetPokerInsuranceTran
                WHERE RowNum = @sLoopStart;

				UPDATE @vDataSet_SetPokerInsuranceTran SET RowID = @sRowID WHERE RowNum = @sLoopStart;
            END;
            ELSE IF
            (
                SELECT RecordState FROM @vDataSet_SetPokerInsuranceTran WHERE RowNum = @sLoopStart
            ) = 'U'
            BEGIN

                UPDATE pn
                SET PokerTranRID = tmp.PokerTranRID,
					PokerTranRefNo = tmp.PokerTranRefNo,
					SeqNo = tmp.SeqNo,
					CapitalChipAmt = tmp.CapitalChipAmt,
					SysBalChipAmt=tmp.SysBalChipAmt,
					BalChipAmt = tmp.BalChipAmt,
					WinLossAmt = tmp.WinLossAmt,
					StartDT = tmp.StartDT,
					EndDT = tmp.EndDT,
					RecStatus = tmp.RecStatus,
					UpdBy = tmp.UpdBy,
					UpdDT = @sNow
                FROM dbo.PokerInsuranceTran                AS pn
                INNER JOIN @vDataSet_SetPokerInsuranceTran AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pn.RowID = tmp.RowID;

            END;
            ELSE IF
            (
                SELECT RecordState FROM @vDataSet_SetPokerInsuranceTran WHERE RowNum = @sLoopStart
            ) = 'D'
            BEGIN
				SET @pErrCode = 1;
				RAISERROR ('Deleted operation is not allowed', 16, 1);
            END;

            SET @sLoopStart = @sLoopStart + 1;

        END;

        -- Return RowID affected
        --SELECT
        --      	RowID = RowID
        --      FROM
        --      	@vDataSet_SetPokerInsuranceTran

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
