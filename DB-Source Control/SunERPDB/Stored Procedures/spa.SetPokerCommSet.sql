SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPokerCommSet]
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
    DECLARE @sThisTableName VARCHAR(50) = 'PokerCommSet', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now();

	DECLARE @vDataSet_SetPokerCommSet TABLE
	(
		RowNum BIGINT,
		RowID BIGINT,
		AgentCodeIn VARCHAR(14),
		CommRate NUMERIC(12, 6),
		YearMth VARCHAR(6),
		RecStatus CHAR(1),
		UpdBy BIGINT,
		UpdDT DATETIME2(7),
		CrtBy BIGINT,
		CrtTimestamp DATETIME2(7),
		DefalultDownLvlCommRate NUMERIC(12, 6),
		RecordState       VARCHAR(1)
	);

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

	INSERT INTO @vDataSet_SetPokerCommSet
	(
	    RowNum,
		RowID,
	    AgentCodeIn,
	    CommRate,
	    YearMth,
	    RecStatus,
	    UpdBy,
	    UpdDT,
	    CrtBy,
	    CrtTimestamp,
		DefalultDownLvlCommRate,
	    RecordState
	)
	SELECT 
	        RowNum = ROW_NUMBER() OVER( ORDER BY 	   T.tmp.value('@RowID', 'BIGINT')),  
			RowID = T.tmp.value('@RowID', 'BIGINT'),
			AgentCodeIn = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
			CommRate = T.tmp.value('@CommRate', 'NUMERIC(12, 6)'),
			YearMth = T.tmp.value('@YearMth', 'VARCHAR(6)'),
			RecStatus = T.tmp.value('@RecStatus', 'CHAR(1)'),
			UpdBy = T.tmp.value('@UpdBy', 'BIGINT'),
			UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)'),
			CrtBy = T.tmp.value('@CrtBy', 'BIGINT'),
			CrtTimestamp = T.tmp.value('@CrtTimestamp', 'DATETIME2(7)'),
			DefalultDownLvlCommRate = T.tmp.value('@DefalultDownLvlCommRate', 'NUMERIC(12, 6)'),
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
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPokerCommSet))
        BEGIN

            IF
            (
                SELECT RecordState FROM @vDataSet_SetPokerCommSet WHERE RowNum = @sLoopStart
            ) = 'I'
            BEGIN

				EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

                INSERT INTO dbo.PokerCommSet
                (
                    RowID,
                    AgentCodeIn,
                    CommRate,
                    YearMth,
                    RecStatus,
                    UpdBy,
                    UpdDT,
                    CrtBy,
                    CrtTimestamp,
					DefalultDownLvlCommRate
                )
                SELECT @sRowID,
                       AgentCodeIn,
                       CommRate,
                       YearMth,
                       RecStatus,
                       UpdBy,
                       @sNow AS UpdDT,
                       CrtBy,
                       @sNow AS CrtTimestamp,
					   DefalultDownLvlCommRate
                FROM @vDataSet_SetPokerCommSet
                WHERE RowNum = @sLoopStart;
				
				UPDATE @vDataSet_SetPokerCommSet SET RowID = @sRowID WHERE RowNum = @sLoopStart;
            END;
            ELSE IF
            (
                SELECT RecordState FROM @vDataSet_SetPokerCommSet WHERE RowNum = @sLoopStart
            ) = 'U'
            BEGIN

                UPDATE pn
                SET pn.AgentCodeIn = tmp.AgentCodeIn,
					pn.CommRate = tmp.CommRate,
					pn.YearMth = tmp.YearMth,
					pn.RecStatus = tmp.RecStatus,
					pn.UpdBy = tmp.UpdBy,
					pn.UpdDT = @sNow,
					pn.DefalultDownLvlCommRate = tmp.DefalultDownLvlCommRate
                FROM dbo.PokerCommSet                AS pn
                INNER JOIN @vDataSet_SetPokerCommSet AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pn.RowID = tmp.RowID;

            END;
            ELSE IF
            (
                SELECT RecordState FROM @vDataSet_SetPokerCommSet WHERE RowNum = @sLoopStart
            ) = 'D'
            BEGIN
				UPDATE pn
                SET pn.RecStatus = 'T',
					pn.UpdBy = tmp.UpdBy,
					pn.UpdDT = @sNow
                FROM dbo.PokerCommSet                AS pn
                INNER JOIN @vDataSet_SetPokerCommSet AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pn.RowID = tmp.RowID;
            END;

            SET @sLoopStart = @sLoopStart + 1;

        END;

        -- Return RowID affected
        --SELECT
        --      	RowID = RowID
        --      FROM
        --      	@vDataSet_SetPokerCommSet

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
