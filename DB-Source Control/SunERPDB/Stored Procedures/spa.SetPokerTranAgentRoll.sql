SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetPokerTranAgentRoll]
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
    DECLARE @sThisTableName VARCHAR(50) = 'PokerTranAgentRoll', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now();

    DECLARE @vDataSet_SetPokerTranAgentRoll TABLE
    (
        RowNum            BIGINT ,
        RowID             BIGINT,
        PokerTranRID      BIGINT,
		PokerAgentRollRID BIGINT,
        AgentCodeIn       VARCHAR(14),
		SeatID            INT,
        SeatType          VARCHAR(5),
        RecStatus         CHAR(1),
        StartDT           DATETIME2(7),
        EndDT             DATETIME2(7),
		ChipAmt           NUMERIC(18, 4),
        TableChipAmt      NUMERIC(18, 4),
        WinLossAmt        NUMERIC(18, 4),
        UpdBy             BIGINT,
        UpdDT             DATETIME2(7),
		CrtBy			  BIGINT,
		CrtTimestamp	  DATETIME2(7),
		PlayType		  VARCHAR(10),
		CustType		  VARCHAR(10),
		CustRid			  BIGINT,
		CustCName		  NVARCHAR(50),
		CustNickName	  NVARCHAR(50),
		SMSStage		  VARCHAR(10),
        RecordState       VARCHAR(1)
    );
	

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    INSERT INTO @vDataSet_SetPokerTranAgentRoll
    (	RowNum,
        RowID,
		PokerAgentRollRID,
        PokerTranRID,	
        AgentCodeIn,
		SeatID,
        SeatType,
        RecStatus,
        StartDT,
        EndDT,
		ChipAmt,
		TableChipAmt,
		WinLossAmt,
        UpdBy,
        UpdDT,
		CrtBy,
		CrtTimestamp,
		PlayType,
		CustType,
		CustRid,
		CustCName,
		CustNickName,
		SMSStage,
        RecordState      
    )
    SELECT ROW_NUMBER() OVER( ORDER BY 	   T.tmp.value('@RowID', 'BIGINT')) AS RowNum,   
		   T.tmp.value('@RowID', 'BIGINT')                                  AS RowID,
           T.tmp.value('@PokerAgentRollRID', 'BIGINT')                      AS PokerAgentRollRID,
           T.tmp.value('@PokerTranRID', 'BIGINT')                           AS PokerTranRID,
           T.tmp.value('@AgentCodeIn', 'VARCHAR(14)')                       AS AgentCodeIn,
           T.tmp.value('@SeatID', 'INT')                                    AS SeatID,
		   T.tmp.value('@SeatType', 'VARCHAR(5)')                           AS SeatType,
           T.tmp.value('@RecStatus', 'CHAR(1)')                             AS RecStatus,
           T.tmp.value('@StartDT', 'DATETIME2(7)')                          AS StartDT,
           T.tmp.value('@EndDT', 'DATETIME2(7)')                            AS EndDT,
		   T.tmp.value('@ChipAmt', 'NUMERIC(18, 4)')						AS ChipAmt,
           T.tmp.value('@TableChipAmt', 'NUMERIC(18, 4)')					AS TableChipAmt,
           T.tmp.value('@WinLossAmt', 'NUMERIC(18, 4)')						AS WinLossAmt,
           T.tmp.value('@UpdBy', 'BIGINT')                                  AS UpdBy,
           T.tmp.value('@UpdDT', 'DATETIME2(7)')                            AS UpdDT,
		   T.tmp.value('@CrtBy', 'BIGINT')									AS CrtBy,
		   T.tmp.value('@CrtTimestamp', 'DATETIME2(7)')						AS CrtTimestamp,
		   T.tmp.value('@PlayType', 'VARCHAR(10)')							AS PlayType,
		   T.tmp.value('@CustType', 'VARCHAR(10)')							AS CustType,
		   T.tmp.value('@CustRid', 'BIGINT')								AS CustRid,
		   T.tmp.value('@CustCName', 'NVARCHAR(50)')						AS CustCName,
		   T.tmp.value('@CustNickName', 'NVARCHAR(50)')						AS CustNickName,
		   T.tmp.value('@SMSStage', 'VARCHAR(10)')							AS SMSStage,
           T.tmp.value('@RecordState', 'VARCHAR(1)')                        AS RecordState
    FROM @pXML.nodes('/DataSet/Record') AS T(tmp)
    WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;
	

    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sLoopStart = 1;
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPokerTranAgentRoll))
        BEGIN

            IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerTranAgentRoll
                WHERE RowNum = @sLoopStart
            ) = 'I'
            BEGIN

				SELECT @sRowID = RowID
                FROM @vDataSet_SetPokerTranAgentRoll
                WHERE RowNum = @sLoopStart

				IF(ISNULL(@sRowID,0) = 0) BEGIN
					EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;                           
				END

                INSERT INTO dbo.PokerTranAgentRoll
                (
                    
						RowID,
						PokerTranRID,
						PokerAgentRollRID,
						AgentCodeIn,
						SeatID,
						SeatType,
						RecStatus,
						StartDT,
						EndDT,
						ChipAmt,
						TableChipAmt,
						WinLossAmt,
						UpdBy,
						UpdDT,
						CrtBy,
						CrtTimestamp,
						PlayType,
						CustType,
						CustRid,
						CustCName,
						CustNickName,
						SMSStage
                )
                SELECT @sRowID,
                       ISNULL(PokerTranRID,0),
                       ISNULL(PokerAgentRollRID,0),  
                       AgentCodeIn,
					   ISNULL(SeatID,0),
					   ISNULL(SeatType,''),
					   RecStatus,
					   StartDT,
					   EndDT,
					   ISNULL(ChipAmt,0),
					   ISNULL(TableChipAmt,0),
					   ISNULL(WinLossAmt,0),
					   UpdBy,
					   @sNow,
					   UpdBy,
					   @sNow,
					   PlayType,
					   ISNULL(CustType, ''),
					   ISNULL(CustRid, 0),
					   ISNULL(CustCName, ''),
					   ISNULL(CustNickName, ''),
					   ISNULL(SMSStage, '')
                FROM @vDataSet_SetPokerTranAgentRoll
                WHERE RowNum = @sLoopStart;

                UPDATE @vDataSet_SetPokerTranAgentRoll
                SET RowID = @sRowID
                WHERE RowNum = @sLoopStart;
            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerTranAgentRoll
                WHERE RowNum = @sLoopStart
            ) = 'U'
            BEGIN

                UPDATE pn
                SET pn.PokerAgentRollRID = tmp.PokerAgentRollRID,
                    pn.PokerTranRID = ISNULL(tmp.PokerTranRID,0),
                    pn.AgentCodeIn = ISNULL(tmp.AgentCodeIn,0),
                    pn.SeatID = ISNULL(tmp.SeatID,0),
                    pn.SeatType =  ISNULL(tmp.SeatType,''), 
                    pn.RecStatus =  ISNULL(tmp.RecStatus,'A'),
                    pn.StartDT = tmp.StartDT,
                    pn.EndDT = tmp.EndDT,
					pn.ChipAmt = ISNULL(tmp.ChipAmt,0),
					pn.TableChipAmt = ISNULL(tmp.TableChipAmt,0),
					pn.WinLossAmt = ISNULL(tmp.WinLossAmt,0),
                    pn.UpdBy = tmp.UpdBy,
                    pn.UpdDT = @sNow,
					pn.PlayType = tmp.PlayType,
					pn.CustType = tmp.CustType,
					pn.CustRid = tmp.CustRid,
					pn.CustCName = tmp.CustCName,
					pn.CustNickName = tmp.CustNickName,
					pn.SMSStage = tmp.SMSStage
                FROM dbo.PokerTranAgentRoll                AS pn
                INNER JOIN @vDataSet_SetPokerTranAgentRoll AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pn.RowID = tmp.RowID;

            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerTranAgentRoll
                WHERE RowNum = @sLoopStart
            ) = 'D'
            BEGIN
                UPDATE pn
                SET pn.RecStatus = 'T',
                    pn.UpdBy = tmp.UpdBy,
                    pn.UpdDT = @sNow
                FROM dbo.PokerTranAgentRoll                AS pn
                INNER JOIN @vDataSet_SetPokerTranAgentRoll AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pn.RowID = tmp.RowID;
            END;

            SET @sLoopStart = @sLoopStart + 1;

        END;

        -- Return RowID affected
        --SELECT
        --      	RowID = RowID
        --      FROM
        --      	@vDataSet_SetPokerTranAgent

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
