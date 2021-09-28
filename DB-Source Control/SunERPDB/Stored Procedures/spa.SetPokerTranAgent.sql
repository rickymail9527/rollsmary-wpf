SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPokerTranAgent]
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
    DECLARE @sThisTableName VARCHAR(50) = 'PokerTranAgent', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now();

    DECLARE @vDataSet_SetPokerTranAgent TABLE
    (
        RowNum            BIGINT ,
        RowID             BIGINT,
        PokaiAppPlayerRID VARCHAR(36),
        PokerTranRID      BIGINT,
        PokerTranRefNo    VARCHAR(20),
        AgentCodeIn       VARCHAR(14),
		AuthAgentCodeIn   VARCHAR(14),
        CapitalAmt        NUMERIC(18, 4),
        ChipAmt           NUMERIC(18, 4),
        TableChipAmt      NUMERIC(18, 4),
        WinLossAmt        NUMERIC(18, 4),
        StartDT           DATETIME2(7),
        EndDT             DATETIME2(7),
		SysRemark         NVARCHAR(200),
		SMSRemark         NVARCHAR(200),
        RecStatus         CHAR(1),
        RecStage          VARCHAR(10),
        CompCommRate      NUMERIC(18, 4),
        AgentCommRate     NUMERIC(18, 4),
        IsOwner           CHAR(1),
        CrtBy             BIGINT,
        CrtTimestamp      DATETIME2(7),
        UpdBy             BIGINT,
        UpdDT             DATETIME2(7),
        RecordState       VARCHAR(1)
    );
	

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    INSERT INTO @vDataSet_SetPokerTranAgent
    (	RowNum,
        RowID,
        PokaiAppPlayerRID,
        PokerTranRID,
        PokerTranRefNo,
        AgentCodeIn,
		AuthAgentCodeIn,
        CapitalAmt,
        ChipAmt,
        TableChipAmt,
        WinLossAmt,
        StartDT,
        EndDT,
		SysRemark,
		SMSRemark,
        RecStatus,
        RecStage,
        CompCommRate,
        AgentCommRate,
        IsOwner,
        CrtBy,
        CrtTimestamp,
        UpdBy,
        UpdDT,
        RecordState
    )
    SELECT ROW_NUMBER() OVER( ORDER BY 	   T.tmp.value('@RowID', 'BIGINT')) AS RowNum,   
		   T.tmp.value('@RowID', 'BIGINT')                  AS RowID,
           T.tmp.value('@PokaiAppPlayerRID', 'VARCHAR(36)') AS PokaiAppPlayerRID,
           T.tmp.value('@PokerTranRID', 'BIGINT')           AS PokerTranRID,
           T.tmp.value('@PokerTranRefNo', 'VARCHAR(20)')    AS PokerTranRefNo,
           T.tmp.value('@AgentCodeIn', 'VARCHAR(14)')       AS AgentCodeIn,
		   T.tmp.value('@AuthAgentCodeIn', 'VARCHAR(14)')   AS AuthAgentCodeIn,
           T.tmp.value('@CapitalAmt', 'NUMERIC(18, 4)')     AS CapitalAmt,
           T.tmp.value('@ChipAmt', 'NUMERIC(18, 4)')        AS ChipAmt,
           T.tmp.value('@TableChipAmt', 'NUMERIC(18, 4)')   AS TableChipAmt,
           T.tmp.value('@WinLossAmt', 'NUMERIC(18, 4)')     AS WinLossAmt,
           T.tmp.value('@StartDT', 'DATETIME2(7)')          AS StartDT,
           T.tmp.value('@EndDT', 'DATETIME2(7)')            AS EndDT,
		   T.tmp.value('@SysRemark', 'NVARCHAR(200)')       AS SysRemark,
		   T.tmp.value('@SMSRemark', 'NVARCHAR(200)')       AS SMSRemark,
           T.tmp.value('@RecStatus', 'CHAR(1)')             AS RecStatus,
           T.tmp.value('@RecStage', 'VARCHAR(10)')          AS RecStage,
           T.tmp.value('@CompCommRate', 'NUMERIC(18, 4)')   AS CompCommRate,
           T.tmp.value('@AgentCommRate', 'NUMERIC(18, 4)')  AS AgentCommRate,
           T.tmp.value('@IsOwner', 'CHAR(1)')               AS IsOwner,
           T.tmp.value('@CrtBy', 'BIGINT')                  AS CrtBy,
           T.tmp.value('@CrtTimestamp', 'DATETIME2(7)')     AS CrtTimestamp,
           T.tmp.value('@UpdBy', 'BIGINT')                  AS UpdBy,
           T.tmp.value('@UpdDT', 'DATETIME2(7)')            AS UpdDT,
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
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPokerTranAgent))
        BEGIN

            IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerTranAgent
                WHERE RowNum = @sLoopStart
            ) = 'I'
            BEGIN

				SELECT @sRowID = RowID
                FROM @vDataSet_SetPokerTranAgent
                WHERE RowNum = @sLoopStart

				IF(ISNULL(@sRowID,0) = 0) BEGIN
					EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;                           
				END

                INSERT INTO dbo.PokerTranAgent
                (
                    RowID,
                    PokaiAppPlayerRID,
                    PokerTranRID,
                    PokerTranRefNo,
                    AgentCodeIn,
					AuthAgentCodeIn,
                    CapitalAmt,
                    ChipAmt,
                    TableChipAmt,
                    WinLossAmt,
                    StartDT,
                    EndDT,
					SysRemark,
					SMSRemark,
                    RecStatus,
                    RecStage,
                    CompCommRate,
                    AgentCommRate,
                    IsOwner,
                    CrtBy,
                    CrtTimestamp,
                    UpdBy,
                    UpdDT
                )
                SELECT @sRowID,
                       ISNULL(PokaiAppPlayerRID,''),
                       PokerTranRID,
                       PokerTranRefNo,  
                       AgentCodeIn,
					   AuthAgentCodeIn,
                       ISNULL( CapitalAmt,0),
                       ISNULL(ChipAmt,0),
                       ISNULL(TableChipAmt,0),
                       ISNULL(WinLossAmt,0),
                       StartDT,
                       EndDT,
					   ISNULL(SysRemark,''),
					   ISNULL(SMSRemark,''),
                       RecStatus,
                       RecStage,
                       isnull(CompCommRate,0),
                       isnull(AgentCommRate,0), 
                       ISNULL(IsOwner,'N'),
                       CrtBy,
                       @sNow            AS CrtTimestamp,
                       UpdBy,
                       @sNow            AS UpdDT
                FROM @vDataSet_SetPokerTranAgent
                WHERE RowNum = @sLoopStart;

                UPDATE @vDataSet_SetPokerTranAgent
                SET RowID = @sRowID
                WHERE RowNum = @sLoopStart;
            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerTranAgent
                WHERE RowNum = @sLoopStart
            ) = 'U'
            BEGIN

                UPDATE pn
                SET pn.PokaiAppPlayerRID = ISNULL(tmp.PokaiAppPlayerRID,''),
                    pn.PokerTranRID = tmp.PokerTranRID,
                    pn.PokerTranRefNo = tmp.PokerTranRefNo,
                    pn.AgentCodeIn = ISNULL(tmp.AgentCodeIn,0),
					pn.AuthAgentCodeIn = tmp.AuthAgentCodeIn,
                    pn.CapitalAmt = ISNULL(tmp.CapitalAmt,0),
                    pn.ChipAmt =  ISNULL(tmp.ChipAmt,0), 
                    pn.TableChipAmt =  ISNULL(tmp.TableChipAmt,0),
                    pn.WinLossAmt = ISNULL(tmp.WinLossAmt,0),
                    pn.StartDT = tmp.StartDT,
                    pn.EndDT = tmp.EndDT,
					pn.SysRemark = ISNULL(tmp.SysRemark,''),
					pn.SMSRemark =ISNULL( tmp.SMSRemark,''),
                    pn.RecStatus = tmp.RecStatus,
                    pn.RecStage = tmp.RecStage,
                    pn.CompCommRate = ISNULL(tmp.CompCommRate,0),
                    pn.AgentCommRate =ISNULL( tmp.AgentCommRate,0),
                    pn.IsOwner = ISNULL(tmp.IsOwner,'N'),
                    pn.UpdBy = tmp.UpdBy,
                    pn.UpdDT = @sNow
                FROM dbo.PokerTranAgent                AS pn
                INNER JOIN @vDataSet_SetPokerTranAgent AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pn.RowID = tmp.RowID;

            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerTranAgent
                WHERE RowNum = @sLoopStart
            ) = 'D'
            BEGIN
                UPDATE pn
                SET pn.RecStatus = 'T',
                    pn.UpdBy = tmp.UpdBy,
                    pn.UpdDT = @sNow
                FROM dbo.PokerTranAgent                AS pn
                INNER JOIN @vDataSet_SetPokerTranAgent AS tmp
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
