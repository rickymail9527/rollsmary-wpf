SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPokerTran]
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
    DECLARE @sThisTableName VARCHAR(50) = 'PokerTran', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now();

					
	--for dbml
	/*
	DECLARE @result table(
		pRowID BIGINT
	)
	SELECT * FROM @result
	RETURN;
	--*/

    DECLARE @vDataSet_SetPokerTran TABLE
    (
        RowNum         BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID          BIGINT,
        RefNo          VARCHAR(20),
        PokaiAppRID    VARCHAR(36),
        GameType       VARCHAR(15),
        CompetitionRID VARCHAR(36),
        CompNo         INT,
        CageCodeIn     VARCHAR(14),
		TableType      VARCHAR(15),
        TableRID       BIGINT,
        CurrCode       VARCHAR(3),
        PokerDate      DATE,
        StartDT        DATETIME2(7),
        EndDT          DATETIME2(7),
        BigBlind       NUMERIC(18, 4),
        SmallBlind     NUMERIC(18, 4),
        MinCapital     NUMERIC(18, 4),
        EntryFee       NUMERIC(18, 4),
        RecStatus      CHAR(1),
        RecStage       VARCHAR(10),
        MinPlayer      INT,
        MaxPlayer      INT,
        PrivacyJoin    VARCHAR(10),
        PrivacyView    VARCHAR(10),
        Remark         NVARCHAR(200),
        CrtBy          BIGINT,
        CrtTimestamp   DATETIME2(7),
        UpdBy          BIGINT,
        UpdDT          DATETIME2(7),
        RecordState    VARCHAR(1)
    );

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    INSERT INTO @vDataSet_SetPokerTran
    (
        RowID,
        RefNo,
        PokaiAppRID,
        GameType,
        CompetitionRID,
        CompNo,
        CageCodeIn,
		TableType,
        TableRID,
        CurrCode,
        PokerDate,
        StartDT,
        EndDT,
        BigBlind,
        SmallBlind,
        MinCapital,
        EntryFee,
        RecStatus,
        RecStage,
        MinPlayer,
        MaxPlayer,
        PrivacyJoin,
        PrivacyView,
        Remark,
        CrtBy,
        CrtTimestamp,
        UpdBy,
        UpdDT,
        RecordState
    )
    SELECT T.tmp.value('@RowID', 'bigint')               AS RowID,
           T.tmp.value('@RefNo', 'varchar(20)')          AS RefNo,
           T.tmp.value('@PokaiAppRID', 'VARCHAR(36)')    AS PokaiAppRID,
           T.tmp.value('@GameType', 'varchar(15)')       AS GameType,
           T.tmp.value('@CompetitionRID', 'VARCHAR(36)') AS CompetitionRID,
           T.tmp.value('@CompNo', 'int')                 AS CompNo,
           T.tmp.value('@CageCodeIn', 'varchar(14)')     AS CageCodeIn,
		   T.tmp.value('@TableType', 'varchar(15)')      AS TableType,
           T.tmp.value('@TableRID', 'bigint')            AS TableRID,
           T.tmp.value('@CurrCode', 'varchar(3)')        AS CurrCode,
           T.tmp.value('@PokerDate', 'date')             AS PokerDate,
           T.tmp.value('@StartDT', 'datetime2(7)')       AS StartDT,
           T.tmp.value('@EndDT', 'datetime2(7)')         AS EndDT,
           T.tmp.value('@BigBlind', 'numeric(18, 4)')    AS BigBlind,
           T.tmp.value('@SmallBlind', 'numeric(18, 4)')  AS SmallBlind,
           T.tmp.value('@MinCapital', 'numeric(18, 4)')  AS MinCapital,
           T.tmp.value('@EntryFee', 'numeric(18, 4)')    AS EntryFee,
           T.tmp.value('@RecStatus', 'char(1)')          AS RecStatus,
           T.tmp.value('@RecStage', 'VARCHAR(10)')       AS RecStage,
           T.tmp.value('@MinPlayer', 'int')              AS MinPlayer,
           T.tmp.value('@MaxPlayer', 'int')              AS MaxPlayer,
           T.tmp.value('@PrivacyJoin', 'varchar(10)')    AS PrivacyJoin,
           T.tmp.value('@PrivacyView', 'varchar(10)')    AS PrivacyView,
           T.tmp.value('@Remark', 'NVARCHAR(200)')            AS Remark,
           T.tmp.value('@CrtBy', 'bigint')               AS CrtBy,
           T.tmp.value('@CrtTimestamp', 'datetime2(7)')  AS CrtTimestamp,
           T.tmp.value('@UpdBy', 'bigint')               AS UpdBy,
           T.tmp.value('@UpdDT', 'datetime2(7)')         AS UpdDT,
           T.tmp.value('@RecordState', 'VARCHAR(1)')     AS RecordState
    FROM @pXML.nodes('/DataSet/Record') AS T(tmp)
    WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;

    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sLoopStart = 1;
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPokerTran))
        BEGIN

            IF
            (
                SELECT RecordState FROM @vDataSet_SetPokerTran WHERE RowNum = @sLoopStart
            ) = 'I'
            BEGIN

		    IF(ISNULL((SELECT dsspt.RowID FROM @vDataSet_SetPokerTran dsspt
			   INNER JOIN dbo.PokerTran pt ON dsspt.RowID = pt.RowID
			   WHERE dsspt.RowNum = @sLoopStart),0))>0
            BEGIN

            SET @pErrCode = 999;
            SET @pErrMsg = N'遊戲已經存在.';
            RETURN;
            
			END;

			IF( SELECT RowID FROM @vDataSet_SetPokerTran WHERE RowNum = @sLoopStart)=0 BEGIN
                EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
				 
				UPDATE  @vDataSet_SetPokerTran  SET RowID=@sRowID
				WHERE RowNum= @sLoopStart
               
			end

                INSERT INTO dbo.PokerTran
                (
                    RowID,
                    RefNo,
                    PokaiAppRID,
                    GameType,
                    CompetitionRID,
                    CompNo,
                    CageCodeIn,
					TableType,
                    TableRID,
                    CurrCode,
                    PokerDate,
                    StartDT,
                    EndDT,
                    BigBlind,
                    SmallBlind,
                    MinCapital,
                    EntryFee,
                    RecStatus,
                    RecStage,
                    MinPlayer,
                    MaxPlayer,
                    PrivacyJoin,
                    PrivacyView,
                    Remark,
                    CrtBy,
                    CrtTimestamp,
                    UpdBy,
                    UpdDT
                )
                SELECT RowID,
                       RefNo,
                       CASE when ISNULL(PokaiAppRID,'') ='' THEN CAST(RowID AS VARCHAR(36)) ELSE PokaiAppRID END  AS  PokaiAppRID,
                       ISNULL(GameType,''),
                       CompetitionRID,
                       CompNo,
                       CageCodeIn,
					   ISNULL(TableType,'texas'),
                       TableRID,
                       CurrCode,
                       PokerDate,
                       StartDT,
                       EndDT,
                       BigBlind,
                       SmallBlind,
                       MinCapital,
                       EntryFee,
                       RecStatus,
                       RecStage,
                       MinPlayer,
                       MaxPlayer,
                       PrivacyJoin,
                       PrivacyView,
                       Remark,
                       CrtBy,
                       @sNow         AS CrtTimestamp,
                       UpdBy,
                       @sNow         AS UpdDT
                FROM @vDataSet_SetPokerTran
                WHERE RowNum = @sLoopStart;

               
            END;
            ELSE IF
            (
                SELECT RecordState FROM @vDataSet_SetPokerTran WHERE RowNum = @sLoopStart
            ) = 'U'
            BEGIN

                UPDATE pn
                SET pn.RefNo = tmp.RefNo,
                    pn.PokaiAppRID =  CASE when ISNULL(tmp.PokaiAppRID,'') ='' THEN pn.PokaiAppRID ELSE tmp.PokaiAppRID END ,
                    pn.GameType = ISNULL(tmp.GameType,''),
                    pn.CompetitionRID = tmp.CompetitionRID,
                    pn.CompNo = tmp.CompNo,
                    pn.CageCodeIn = tmp.CageCodeIn,
					pn.TableType = ISNULL(tmp.TableType,'texas'),
                    pn.TableRID = tmp.TableRID,
                    pn.CurrCode = tmp.CurrCode,
                    pn.PokerDate = tmp.PokerDate,
                    pn.StartDT = tmp.StartDT,
                    pn.EndDT = tmp.EndDT,
                    pn.BigBlind = tmp.BigBlind,
                    pn.SmallBlind = tmp.SmallBlind,
                    pn.MinCapital = tmp.MinCapital,
                    pn.EntryFee = tmp.EntryFee,
                    pn.RecStatus = tmp.RecStatus,
                    pn.RecStage = tmp.RecStage,
                    pn.MinPlayer = tmp.MinPlayer,
                    pn.MaxPlayer = tmp.MaxPlayer,
                    pn.PrivacyJoin = tmp.PrivacyJoin,
                    pn.PrivacyView = tmp.PrivacyView,
                    pn.Remark = tmp.Remark,
                    pn.UpdBy = tmp.UpdBy,
                    pn.UpdDT = @sNow
                FROM dbo.PokerTran                AS pn
                INNER JOIN @vDataSet_SetPokerTran AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pn.RowID = tmp.RowID;

            END;
            ELSE IF
            (
                SELECT RecordState FROM @vDataSet_SetPokerTran WHERE RowNum = @sLoopStart
            ) = 'D'
            BEGIN

		    IF(ISNULL((SELECT dsspt.RowID FROM @vDataSet_SetPokerTran dsspt
			           INNER JOIN dbo.PokerTran pt ON dsspt.RowID = pt.RowID
			           WHERE dsspt.RowNum = @sLoopStart),0))=0
            BEGIN

            SET @pErrCode = 999;
            SET @pErrMsg = N'遊戲不存在.';
            RETURN;
			 
			END;


                UPDATE pn
                SET pn.RecStatus = 'T',
                    pn.UpdBy = tmp.UpdBy,
                    pn.UpdDT = @sNow
                FROM dbo.PokerTran                AS pn
                INNER JOIN @vDataSet_SetPokerTran AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pn.RowID = tmp.RowID;

            END;

            SET @sLoopStart = @sLoopStart + 1;

        END;

        -- Return RowID affected
        SELECT RowID AS RowID
        FROM @vDataSet_SetPokerTran;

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
