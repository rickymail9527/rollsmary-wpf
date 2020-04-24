SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPokerTranCentreResponse]
    @pRowID       BIGINT = 0,
    @pAgentCodeIn VARCHAR(14) = '',
	@pCardCode    NVARCHAR(5),
    @pUUID        VARCHAR(30) = '',
    @pRecType     VARCHAR(20) = '', -- ECHIP_B, EIOU, HOLD_STORE
    @pUpdBy       BIGINT = 1000000000,
    @pMainCompNo  INT,
    @pTestMode    INT = 0,          -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken  VARCHAR(64),
    @pErrCode     INT           = 0 OUTPUT,
    @pErrMsg      NVARCHAR(200) OUTPUT
AS
--DECLARE
--    @pRowID       BIGINT = 0,
--    @pAgentCodeIn VARCHAR(14) = '1000031235',
--	@pCardCode    NVARCHAR(5) = 'A',
--    @pUUID        VARCHAR(30) = '20191017150637148_2100_STC',
--    @pRecType     VARCHAR(20) = 'ECHIP_B', -- ECHIP_B, EIOU, HOLD_STORE
--    @pUpdBy       BIGINT = 1000000000,
--    @pMainCompNo  INT = 21,
--    @pTestMode    INT = 0,          -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
--    @pNonceToken  VARCHAR(64)= '',
--    @pErrCode     INT           = 0,
--    @pErrMsg      NVARCHAR(200)

BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;
    ----------result set-----------
    --DECLARE @sResultSet TABLE (
    --  RowID  BIGINT
    --)     
    --SELECT * FROM @sResultSet; RETURN
    ---------end result set--------

    DECLARE @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sNow DATETIME2 = dbo.fnUTC8Now(),
            @sRollingCentreBatchGuid VARCHAR(30) = '',
            @sRollingCentreRefNo VARCHAR(30) = '';

    DECLARE @sXML XML;

	DECLARE @sCompNo INT;

    DECLARE @sTmpPokerTranCentre TABLE
    (
        RowID             BIGINT         NOT NULL,
        PokerAgentRollRID BIGINT         NOT NULL,
        AgentCodeIn       VARCHAR(14)    NOT NULL,
        CompNo            INT            NOT NULL,
        CageCodeIn        VARCHAR(14)    NOT NULL,
        CageDate          DATE           NOT NULL,
        CageShift         CHAR(1)        NOT NULL,
        CrtBy             BIGINT         NOT NULL,
        CrtTimestamp      DATETIME2      NOT NULL,
        PokerCentreRID    BIGINT         NOT NULL,
        UUID              VARCHAR(30)    NOT NULL,
        TranRefRID        BIGINT         NOT NULL,
        TranRefNo         VARCHAR(50)    NOT NULL,
        RecStatus         CHAR(1)        NOT NULL,
        RecType           VARCHAR(20)    NOT NULL,
        TranType          VARCHAR(5)     NOT NULL,
        CurrCode          VARCHAR(3)     NOT NULL,
        SettlementRID     BIGINT         NOT NULL,
        Amount            NUMERIC(18, 4) NOT NULL,
        ReqChipBAmt       NUMERIC(18, 4) NOT NULL,
        ReqIOUAmt         NUMERIC(18, 4) NOT NULL,
        ReqCashAmt        NUMERIC(18, 4) NOT NULL,
		ReqNoCommAmt      NUMERIC(18, 4) NOT NULL,
        ChipAmt           NUMERIC(18, 4) NOT NULL,
        SourceType        VARCHAR(15)    NOT NULL,
        HasIVR            CHAR(1)        NOT NULL,
        UpdBy             BIGINT         NOT NULL,
        UpdDT             DATETIME2      NOT NULL,
        RecordState       VARCHAR(1)     NOT NULL
    );

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    WITH cteResponse AS
    (
        SELECT 'ECHIP_B'        AS RecType,
               ect.wTranType    AS TranType,
               ect.wAgentCodeIn AS AgentCodeIn,
               ect.wCompNo      AS CompNo,
               ect.wCageCodeIn  AS CageCodeIn,
               ect.RowID        AS TranRefRID,
               ect.wRefNo       AS TranRefNo,
               ect.wCurrCode    AS CurrCode,
               ect.wCashChip    AS Amount,
               ect.wStoreType   AS SourceType,
               ect.wUpdBy       AS UpdBy,
               ect.wDate        AS CageDate,
               ect.wShift       AS CageShift
        FROM RollsMary.dbo.eChipTran AS ect
        WHERE @pRecType = 'ECHIP_B'
              AND ect.wGuid = @pUUID
              AND ect.wIsInternal = 'N'
              AND ect.wPrtPage = 1
        UNION ALL
        SELECT 'EIOU'           AS RecType,
               eit.wTranType    AS TranType,
               eit.wAgentCodeIn AS AgentCodeIn,
               eit.wCompNo      AS CompNo,
               eit.wCageCodeIn  AS CageCodeIn,
               eit.RowID        AS TranRefRID,
               eit.wRefNo       AS TranRefNo,
               eit.wCurrCode    AS CurrCode,
               eit.wAmount      AS Amount,
               ''               AS SourceType,
               eit.wUpdBy       AS UpdBy,
               eit.wDate        AS CageDate,
               eit.wShift       AS CageShift
        FROM RollsMary.dbo.eIOUTran AS eit
        WHERE @pRecType = 'EIOU'
              AND eit.wGuid = @pUUID
        UNION ALL
        SELECT 'HOLD_STORE'     AS RecType,
               ect.wTranType    AS TranType,
               ect.wAgentCodeIn AS AgentCodeIn,
               ect.wCompNo      AS CompNo,
               ect.wCageCodeIn  AS CageCodeIn,
               ect.RowID        AS TranRefRID,
               ect.wRefNo       AS TranRefNo,
               ect.wCurrCode    AS CurrCode,
               ect.wAmount      AS Amount,
               ''               AS SourceType,
               ect.wUpdBy       AS UpdBy,
               ect.wDate        AS CageDate,
               ect.wShift       AS CageShift
        FROM RollsMary.dbo.eCapitalTran AS ect
        WHERE @pRecType = 'HOLD_STORE'
              AND ect.wGuid = @pUUID
              AND ect.wPrtPage = 1
    )
    SELECT *
    INTO #sResponse
    FROM cteResponse;

	--SELECT  'PrintResponse',* FROM #sResponse

	SELECT TOP 1 @sCompNo = CompNo FROM #sResponse AS sr

    --Get BatchGuid, RefNo From Rolling Centre
    BEGIN
        SELECT @sRollingCentreBatchGuid = erc.wBatchGuid,
               @sRollingCentreRefNo     = erc.wRefNo
        FROM RollsMary.dbo.eRollingCentreDtl    AS ercd
        INNER JOIN RollsMary.dbo.eRollingCentre AS erc
            ON erc.wBatchGuid = ercd.wBatchGuid
        WHERE ercd.wGuid = @pUUID;
    END;
	
	
    SELECT par.RowID,
           par.AgentCodeIn,
           par.AuthAgentCodeIn,
           par.CurrCode,
           par.ChipCode,
           par.FxRate,
           par.CapitalAmt,
           par.ChipAmt,
           par.TableChipAmt,
           par.WinLossAmt,
           par.StartDT,
           par.EndDT,
           par.SysRemark,
           par.SMSRemark,
           par.RecStatus,
           par.RecStage,
           par.UpdBy,
           par.UpdDT,
           par.CompCommRate,
           par.AgentCommRate,
           par.IsOwner,
           par.CrtBy,
           par.CrtTimestamp,
           par.RollingCentreBatchGuid,
           par.RollingCentreRefNo
    INTO #sTmpPokerAgentRoll
    FROM dbo.PokerAgentRoll AS par
	INNER JOIN #sResponse AS sr
		ON sr.AgentCodeIn = par.AgentCodeIn
		AND sr.CompNo = par.CompNo
    WHERE par.AgentCodeIn = @pAgentCodeIn AND par.CardCode=@pCardCode
          AND par.RecStatus = 'A' 
		AND ISNULL(@pRowID,0)<>0;

	--SELECT 'TmpPokerAgentRoll', * FROM #sTmpPokerAgentRoll AS stpar;

    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        -- 未有PokerAgentRoll, 要先CREATE
        IF NOT EXISTS (SELECT 1 FROM #sTmpPokerAgentRoll AS stpar)
           AND ISNULL(@pRowID, 0) = 0
        BEGIN;

			IF (SELECT COUNT(1) FROM dbo.PokerAgentRoll WHERE AgentCodeIn=@pAgentCodeIn AND CardCode=@pCardCode AND CompNo = @sCompNo AND RecStatus='A')=0 BEGIN

		
            EXEC spa.GetRowID @pMainCompNo, 'PokerAgentRoll', @sRowID OUTPUT;

            WITH cteData AS
            (
                SELECT @sRowID                                              AS RowID,
                       ma.wAgentCodeIn                                      AS AgentCodeIn,
                       ma.wAgentCodeIn                                      AS AuthAgentCodeIn,
					   @pCardCode											AS CardCode,
                       rp.CompNo                                            AS CompNo,
                       rp.CageCodeIn                                        AS CageCodeIn,
                       rp.CurrCode                                          AS CurrCode,
                       'HKD'                                                AS ChipCode,
                       fgclbd.wFxRate                                       AS FxRate,
                       0                                                    AS CapitalAmt,
                       0                                                    AS ChipAmt,
                       0                                                    AS TableChipAmt,
                       0                                                    AS WinLossAmt,
                       @sNow                                                AS StartDT,
                       NULL                                                 AS EndDT,
                       ''                                                   AS SysRemark,
                       ''                                                   AS SMSRemark,
                       'A'                                                  AS RecStatus,
                       'ACTIVE'                                             AS RecStage,
                       @pUpdBy                                              AS UpdBy,
                       @sNow                                                AS UpdDT,
                       CAST(ISNULL(compCR.ItemValue, 0) AS NUMERIC(18, 4))  AS CompCommRate,
                       CAST(ISNULL(agentCR.ItemValue, 0) AS NUMERIC(18, 4)) AS AgentCommRate,
                       'N'                                                  AS IsOwner,
                       @pUpdBy                                              AS CrtBy,
                       @sNow                                                AS CrtTimestamp,
                       @sRollingCentreBatchGuid                             AS RollingCentreBatchGuid,
                       @sRollingCentreRefNo                                 AS RollingCentreRefNo,
                       'I'                                                  AS RecordState
                FROM #sResponse                                               AS rp
                INNER JOIN RollsMary.dbo.mAgent                               AS ma
                    ON ma.wAgentCodeIn = rp.AgentCodeIn
                LEFT JOIN dbo.SysTable                                        AS compCR
                    ON compCR.ItemCode = 'POKER_COMP_COMMRATE'
                LEFT JOIN dbo.SysTable                                        AS agentCR
                    ON agentCR.ItemCode = 'POKER_AGENT_COMMRATE'
                LEFT JOIN RollsMary.dbo.fnGetCurrListByDate('', 'HKD', @sNow) AS fgclbd
                    ON fgclbd.wCurr = rp.CurrCode
            )
            SELECT @sXML =
                (
                    SELECT * FROM cteData FOR XML RAW('Record'), ROOT('DataSet')
                );

			--SELECT @sXML

            EXEC spa.SetPokerAgentRoll @pXML = @sXML,                -- xml
                                       @pMainCompNo = @pMainCompNo,  -- int
                                       @pTestMode = 0,               -- int
                                       @pNonceToken = '',            -- varchar(64)
                                       @pErrCode = @pErrCode OUTPUT, -- int
                                       @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)
			END
            IF @pErrCode <> 0
            BEGIN
                RAISERROR(@pErrMsg, 16, 1);
            END;

            SET @sXML = NULL;
            SET @sRowID = 0;
        END;
        ELSE IF EXISTS
        (
            SELECT 1
            FROM #sTmpPokerAgentRoll AS stpar
            WHERE ISNULL(stpar.RollingCentreRefNo, '') = ''
                  OR ISNULL(stpar.RollingCentreBatchGuid, '') = ''
        )
        BEGIN;




        ; WITH cteData AS
            (
                SELECT stpar.RowID,
                       stpar.AgentCodeIn,
                       stpar.AuthAgentCodeIn,
                       stpar.CurrCode,
                       stpar.ChipCode,
                       stpar.FxRate,
                       stpar.CapitalAmt,
                       stpar.ChipAmt,
                       stpar.TableChipAmt,
                       stpar.WinLossAmt,
                       stpar.StartDT,
                       stpar.EndDT,
                       stpar.SysRemark,
                       stpar.SMSRemark,
                       stpar.RecStatus,
                       stpar.RecStage,
                       stpar.UpdBy,
                       stpar.UpdDT,
                       stpar.CompCommRate,
                       stpar.AgentCommRate,
                       stpar.IsOwner,
                       stpar.CrtBy,
                       stpar.CrtTimestamp,
                       @sRollingCentreBatchGuid AS RollingCentreBatchGuid,
                       @sRollingCentreRefNo     AS RollingCentreRefNo,
                       'U'                      AS RecordState
                FROM #sTmpPokerAgentRoll AS stpar
            )
            SELECT @sXML =
                (
                    SELECT * FROM cteData FOR XML RAW('Record'), ROOT('DataSet')
                );

            EXEC spa.SetPokerAgentRoll @pXML = @sXML,                -- xml
                                       @pMainCompNo = @pMainCompNo,  -- int
                                       @pTestMode = 0,               -- int
                                       @pNonceToken = '',            -- varchar(64)
                                       @pErrCode = @pErrCode OUTPUT, -- int
                                       @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)

            IF @pErrCode <> 0
            BEGIN
                RAISERROR(@pErrMsg, 16, 1);
            END;

            SET @sXML = NULL;
            SET @sRowID = 0;
        END;

        -- FUND_OUT 時, 會先gen FUND_OUT request
        IF EXISTS
        (
            SELECT 1
            FROM #sResponse AS sr
            WHERE (
                      (
                          sr.RecType = 'EIOU'
                          AND sr.TranType LIKE '%R%'
                      )
                      OR
                      (
                          sr.RecType = 'ECHIP_B'
                          AND sr.TranType = 'CS'
                      )
                  )
        )
           AND NOT EXISTS
        (
            SELECT 1
            FROM #sResponse               AS dspta
            INNER JOIN dbo.PokerAgentRoll AS par
                ON par.AgentCodeIn = dspta.AgentCodeIn
                   AND par.CageCodeIn = dspta.CageCodeIn
                   AND par.CurrCode = dspta.CurrCode
				   AND par.CompNo = dspta.CompNo
                   AND par.RecStatus = 'A'
            INNER JOIN dbo.PokerCentre    AS pc
                ON pc.PokerAgentRollRID = par.RowID
                   AND pc.RecType = 'FUND_OUT'
        )
        BEGIN
            EXEC spa.GetRowID @pMainCompNo, 'PokerTranCentre', @sRowID OUTPUT;

            INSERT INTO @sTmpPokerTranCentre
            (
                RowID,
                PokerAgentRollRID,
                AgentCodeIn,
                CompNo,
                CageCodeIn,
                CageDate,
                CageShift,
                CrtBy,
                CrtTimestamp,
                PokerCentreRID,
                UUID,
                TranRefRID,
                TranRefNo,
                RecStatus,
                RecType,
                TranType,
                CurrCode,
                SettlementRID,
                Amount,
                ReqChipBAmt,
                ReqIOUAmt,
                ReqCashAmt,
				ReqNoCommAmt,
                ChipAmt,
                SourceType,
                HasIVR,
                UpdBy,
                UpdDT,
                RecordState
            )
            SELECT @sRowID,
                   par.RowID         AS PokerAgentRollRID,
                   dspta.AgentCodeIn AS AgentCodeIn,
                   dspta.CompNo,
                   dspta.CageCodeIn,
                   ISNULL(cs.wDate, @sNow),
                   ISNULL(cs.wShift, 1),
                   dspta.UpdBy,
                   @sNow,
                   0,
                   '',
                   0,
                   '',
                   'A',
                   'FUND_OUT',
                   '',
                   dspta.CurrCode,
                   0,
                   ISNULL(pc.Amount, 0),
                   0,
                   0,
                   0,
				   0,
                   ISNULL(pc.ChipAmt, 0),
                   '',
                   'N',
                   dspta.UpdBy,
                   @sNow,
                   IIF(ISNULL(pc.RowID, 0) = 0, 'I', 'U')
            FROM #sResponse                    AS dspta
            INNER JOIN dbo.PokerAgentRoll      AS par
                ON par.AgentCodeIn = dspta.AgentCodeIn
                   AND par.CageCodeIn = dspta.CageCodeIn
                   AND par.CurrCode = dspta.CurrCode
				   AND par.CompNo = dspta.CompNo
                   AND par.RecStatus = 'A'
            LEFT JOIN dbo.PokerCentre          AS pc
                ON pc.PokerAgentRollRID = par.RowID
                   AND pc.RecType = 'FUND_OUT'
            LEFT JOIN RollsMary.dbo.eCompShift AS cs (NOLOCK)
                ON dspta.CompNo = cs.wCompNo
                   AND cs.wCageCodeIn = dspta.CageCodeIn
                   AND cs.wComplete = 0;

            --UPDATE @vDataSet_PokerAddCapitalRequest
            --             SET RowID = @sPokerTranCentreRowID
            --         WHERE RowNum = @sLoopStart;  


            --         SET @sXML =
            --         (
            --             SELECT tptc.RowID,
            --                    tptc.PokerAgentRollRID,
            --                    tptc.AgentCodeIn,
            --                    tptc.CompNo,
            --                    tptc.CageCodeIn,
            --                    tptc.CrtBy,
            --                    tptc.CrtTimestamp,
            --                    tptc.PokerCentreRID,
            --                    tptc.UUID,
            --                    tptc.TranRefRID,
            --                    tptc.TranRefNo,
            --                    tptc.RecStatus,
            --                    tptc.RecType,
            --                    tptc.TranType,
            --                    tptc.CurrCode,
            --                    tptc.SettlementRID,
            --                    tptc.Amount,
            --                    tptc.ReqChipBAmt,
            --                    tptc.ReqIOUAmt,
            --                    tptc.ReqCashAmt,
            --                    tptc.ChipAmt,
            --                    tptc.SourceType,
            --                    tptc.HasIVR,
            --                    tptc.UpdBy,
            --                    tptc.UpdDT,
            --                    tptc.RecordState
            --             FROM @sTmpPokerTranCentre AS tptc
            --             FOR XML RAW('Record'), ROOT('DataSet')
            --         );

            --         EXEC spa.SetPokerTranCentre @pXML = @sXML,
            --                                     @pMainCompNo = @pMainCompNo,
            --                                     @pTestMode = 0,
            --                                     @pNonceToken = '',
            --                                     @pErrCode = @pErrCode OUTPUT,
            --                                     @pErrMsg = @pErrMsg OUTPUT;

            --         IF @pErrCode <> 0
            --         BEGIN
            --             RAISERROR(@pErrMsg, 16, 1);
            --         END;

            --SET @sXML = NULL;
            SET @sRowID = 0;
        END;

        -- 玩家買碼, 保險FILL/CREDIT
        BEGIN;

	


          ;WITH cteRequest AS
            (
                -- 有 request
                SELECT ptc.RowID,
                       ptc.PokerAgentRollRID AS PokerAgentRollRID,
					   ptc.CompNo
                FROM dbo.PokerCentre AS ptc
                WHERE ptc.RowID = @pRowID
                      AND ptc.RecType IN ( 'FUND_IN', 'FUND_OUT', 'FILL', 'CREDIT' )
                      AND ptc.RecStatus = 'A'
                UNION
                -- 冇 request
                SELECT 0         AS RowID,
                       par.RowID AS PokerAgentRollRID,
					   par.CompNo
                FROM dbo.PokerAgentRoll AS par
                WHERE par.AgentCodeIn = @pAgentCodeIn AND
					  par.CardCode=@pCardCode 
                      AND par.RecStatus = 'A'
                      AND ISNULL(@pRowID, 0) = 0
            )
            INSERT INTO @sTmpPokerTranCentre
            (
                RowID,
                PokerAgentRollRID,
                AgentCodeIn,
                CompNo,
                CageCodeIn,
                CageDate,
                CageShift,
                CrtBy,
                CrtTimestamp,
                PokerCentreRID,
                UUID,
                TranRefRID,
                TranRefNo,
                RecStatus,
                RecType,
                TranType,
                CurrCode,
                SettlementRID,
                Amount,
                ReqChipBAmt,
                ReqIOUAmt,
                ReqCashAmt,
				ReqNoCommAmt,
                ChipAmt,
                SourceType,
                HasIVR,
                UpdBy,
                UpdDT,
                RecordState
            )
            SELECT 0                   AS RowID,
                   rt.PokerAgentRollRID,
                   rp.AgentCodeIn,
                   rp.CompNo,
                   rp.CageCodeIn,
                   rp.CageDate,
                   rp.CageShift,
                   rp.UpdBy            AS CrtBy,
                   @sNow               AS CrtTimestamp,
                   ISNULL(rt.RowID, 0) AS PokerCentreRID,
                   @pUUID              AS UUID,
                   rp.TranRefRID,
                   rp.TranRefNo,
                   'T'                 AS RecStatus,
                   rp.RecType,
                   rp.TranType,
                   rp.CurrCode,
                   0                   AS SettlementRID,
                   rp.Amount,
                   0                   AS ReqChipBAmt,
                   0                   AS ReqIOUAmt,
                   0                   AS ReqCashAmt,
				   0				   AS ReqNoCommAmt,
                   0                   AS ChipAmt,
                   rp.SourceType,
                   'N'                 AS HasIVR,
                   @pUpdBy             AS UpdBy,
                   @sNow               AS UpdDT,
                   'I'                 AS RecordState
            FROM #sResponse      AS rp
            LEFT JOIN cteRequest AS rt
                ON rt.CompNo = rp.CompNo

        END;
	
        SET @sXML =
        (
            SELECT *
            FROM @sTmpPokerTranCentre AS stptc
            FOR XML RAW('Record'), ROOT('DataSet')
        );

        IF (@sXML IS NULL)
        BEGIN
            SET @pErrCode = 888;
            RAISERROR(N'找不到相關記錄', 16, 1);
        END;

        EXEC spa.SetPokerTranCentre @pXML = @sXML,
                                    @pMainCompNo = @pMainCompNo,
                                    @pTestMode = 0,
                                    @pNonceToken = '',
                                    @pErrCode = @pErrCode OUTPUT,
                                    @pErrMsg = @pErrMsg OUTPUT;

        IF @pErrCode <> 0
        BEGIN
            RAISERROR(@pErrMsg, 16, 1);
        END;

        -- Return RowID affected
        --SELECT
        --      	RowID = RowID
        --      FROM
        --      	@vDataSet_SetPokerTranCentre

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

			--SET @sProcedureName = 'SetPokerTranCentreResponse'
			--SELECT @pErrMsg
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

	IF OBJECT_ID('tempdb..#sResponse') IS NOT NULL
	DROP TABLE #sResponse

	IF OBJECT_ID('tempdb..#sTmpPokerAgentRoll') IS NOT NULL
	DROP TABLE #sTmpPokerAgentRoll

END;




GO
