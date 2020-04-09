SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPokerAgentFundIn_ByPokerAgentRollRID]
(
    /*
      版面：POKER出碼確認->修改
	  EXEC [spq].[GetPokerTranCentreResponse_ByPokerAgentRollRID] 10000002010463

	  2019-04-26  加"TotSetAmt" 還款金額Column
   */
    @pPokerAgentRollRID AS BIGINT
)
AS

--DECLARE @pPokerTranCentreRID AS BIGINT = 10000002010198

BEGIN
    SET NOCOUNT ON;

    DECLARE @sReturnResult TABLE
    (
        AgentCode_Old NVARCHAR(20),
        AgentCodeIn   VARCHAR(14),
        CurrCode      VARCHAR(3),
        TranType      VARCHAR(5),
        Amount        DECIMAL(18, 4),
        TotSetAmt     DECIMAL(18, 4), --2019-04-26  加"TotSetAmt" 還款金額Column
        RecType       VARCHAR(20),    -- EIOU, ECHIP_B
        IOURefNo      VARCHAR(15),
        TranRefRID    BIGINT,
        UUID          VARCHAR(30),
        IsVoid        CHAR(1)
    );


    WITH cteAllFundInLst AS
    (
        SELECT pc.RowID,
               pc.AgentCodeIn
        FROM dbo.PokerCentre AS pc
        WHERE pc.PokerAgentRollRID = @pPokerAgentRollRID
              AND pc.RecType = 'FUND_IN'
    ),
         cteData AS
    (
        SELECT ma.wAgentCode_Old                                  AS AgentCode_Old,
               ma.wAgentCodeIn                                    AS AgentCodeIn,
               ect.wCurrCode                                      AS CurrCode,
               ect.wTranType                                      AS TranType,
               SUM(ect.wCashChip)                                 AS Amount,
               0.0                                                AS TotSetAmt, --2019-04-26  加"TotSetAmt" 還款金額Column
               ''                                                 AS IOURefNo,
               0                                                  AS TranRefRID,
               ptc.UUID                                           AS UUID,
               ptc.RecType,
               IIF(ISNULL(etc.wRollBackGuid, '') <> '', 'Y', 'N') AS IsVoid
        FROM dbo.PokerCentre                     AS ptc
        INNER JOIN cteAllFundInLst               AS fil
            ON fil.RowID = ptc.PokerCentreRID
               AND fil.AgentCodeIn = ptc.AgentCodeIn
        INNER JOIN RollsMary.dbo.eChipTran       AS ect
            ON ect.RowID = ptc.TranRefRID
        INNER JOIN RollsMary.dbo.eTransferCentre AS etc
            ON etc.wGuid = ect.wGuid
        INNER JOIN RollsMary.dbo.mAgent          AS ma
            ON ma.wAgentCodeIn = ect.wAgentCodeIn
        WHERE ptc.RecType = 'ECHIP_B'
              AND ect.wIsInternal = 'N'
        GROUP BY ma.wAgentCode_Old,
                 ma.wAgentCodeIn,
                 ect.wCurrCode,
                 ect.wTranType,
                 ptc.RecType,
                 ptc.UUID,
                 IIF(ISNULL(etc.wRollBackGuid, '') <> '', 'Y', 'N')
        UNION ALL
        SELECT ma.wAgentCode_Old AS AgentCode_Old,
               ma.wAgentCodeIn   AS AgentCodeIn,
               ptc.CurrCode      AS CurrCode,
               ptc.TranType      AS TranType,
               SUM(ptc.Amount)   AS Amount,
               0.0               AS TotSetAmt, --2019-04-26  加"TotSetAmt" 還款金額Column
               ''                AS IOURefNo,
               0                 AS TranRefRID,
               ptc.UUID          AS UUID,
               ptc.RecType,
               'N'               AS IsVoid
        FROM dbo.PokerCentre            AS ptc
        INNER JOIN cteAllFundInLst      AS fil
            ON fil.RowID = ptc.PokerCentreRID
               AND fil.AgentCodeIn = ptc.AgentCodeIn
        INNER JOIN RollsMary.dbo.mAgent AS ma
            ON ma.wAgentCodeIn = ptc.AgentCodeIn
        WHERE ptc.RecType = 'CASH'
        GROUP BY ma.wAgentCode_Old,
                 ma.wAgentCodeIn,
                 ptc.CurrCode,
                 ptc.TranType,
                 ptc.UUID,
                 ptc.RecType
        UNION ALL
        SELECT ma.wAgentCode_Old,
               ma.wAgentCodeIn,
               eit.wCurrCode,
               eit.wTranType,
               eit.wAmount    AS Amount,
               eit.wTotSetAmt AS TotSetAmt, --2019-04-26  加"TotSetAmt" 還款金額Column
               eit.wRefNo     AS RefNo,
               ptc.TranRefRID,
               ptc.UUID       AS UUID,
               ptc.RecType,
               eit.wIsVoid    AS IsVoid
        FROM dbo.PokerCentre              AS ptc
        INNER JOIN cteAllFundInLst        AS fil
            ON fil.RowID = ptc.PokerCentreRID
               AND fil.AgentCodeIn = ptc.AgentCodeIn
        INNER JOIN RollsMary.dbo.eIOUTran AS eit
            ON eit.RowID = ptc.TranRefRID
        INNER JOIN RollsMary.dbo.mAgent   AS ma
            ON ma.wAgentCodeIn = eit.wAgentCodeIn
        WHERE ptc.RecType = 'EIOU'
              AND ptc.TranType LIKE '%O%'
    --UNION ALL
    --  -- 退碼時Display借過的marker
    --  SELECT ma.wAgentCode_Old,
    --         ma.wAgentCodeIn,
    --         eit.wCurrCode,
    --         eit.wTranType,
    --         eit.wAmount AS Amount,
    --eit.wTotSetAmt AS TotSetAmt,  --2019-04-26  加"TotSetAmt" 還款金額Column
    --         eit.wRefNo  AS RefNo,
    --         ptc.TranRefRID,
    --         ptc.UUID    AS UUID,
    --         ptc.RecType,
    --         eit.wIsVoid AS IsVoid
    --  FROM dbo.PokerCentre          AS optc
    --  INNER JOIN dbo.PokerCentre    AS ptc
    --      ON ptc.PokerAgentRollRID = optc.PokerAgentRollRID
    --  INNER JOIN RollsMary.dbo.eIOUTran AS eit
    --      ON eit.RowID = ptc.TranRefRID
    --  INNER JOIN RollsMary.dbo.mAgent   AS ma
    --      ON ma.wAgentCodeIn = eit.wAgentCodeIn
    --  WHERE ptc.PokerAgentRollRID = PokerAgentRollRID
    --        AND ptc.RecType = 'EIOU'
    --        AND optc.RecType = 'FUND_OUT'
    )
    INSERT INTO @sReturnResult
    (
        AgentCode_Old,
        AgentCodeIn,
        CurrCode,
        TranType,
        Amount,
        TotSetAmt,
        RecType,
        IOURefNo,
        TranRefRID,
        UUID,
        IsVoid
    )
    SELECT srr.AgentCode_Old,
           srr.AgentCodeIn,
           srr.CurrCode,
           srr.TranType,
           srr.Amount,
           srr.TotSetAmt,
           srr.RecType,
           srr.IOURefNo,
           srr.TranRefRID,
           srr.UUID,
           srr.IsVoid
    FROM cteData AS srr
    WHERE srr.IsVoid = 'N';

    SELECT *
    FROM @sReturnResult AS srr;
END;













GO
