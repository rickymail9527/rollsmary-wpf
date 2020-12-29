SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPokerAgentRollDtl_ByAgentCodeIn]
(@pAgentCodeIn AS VARCHAR(14))
AS
BEGIN
    SET NOCOUNT ON;
    WITH cteResponse AS
    (
        SELECT ptc.PokerCentreRID,
               ptc.AgentCodeIn,
               SUM(IIF(ptc.TranType = 'CR', 1, -1) * ect.wCashChip) AS Amount,
               ptc.RecType
        FROM dbo.PokerCentre                     AS ptc
        INNER JOIN RollsMary.dbo.eChipTran       AS ect
            ON ect.RowID = ptc.TranRefRID
        INNER JOIN RollsMary.dbo.eTransferCentre AS etc
            ON etc.wGuid = ect.wGuid
        INNER JOIN RollsMary.dbo.mAgent          AS ma
            ON ma.wAgentCodeIn = ect.wAgentCodeIn
        WHERE ptc.RecType = 'ECHIP_B'
              AND ect.wIsInternal = 'N'
              AND ISNULL(etc.wRollBackGuid, '') = ''
        GROUP BY ptc.PokerCentreRID,
                 ptc.AgentCodeIn,
                 ptc.RecType
        UNION
        SELECT ptc.PokerCentreRID,
               ptc.AgentCodeIn,
               SUM(IIF(ptc.TranType LIKE '%O%', 1, -1) * eit.wAmount) AS Amount,
               ptc.RecType
        FROM dbo.PokerCentre              AS ptc
        INNER JOIN RollsMary.dbo.eIOUTran AS eit
            ON eit.RowID = ptc.TranRefRID
        INNER JOIN RollsMary.dbo.mAgent   AS ma
            ON ma.wAgentCodeIn = eit.wAgentCodeIn
        WHERE ptc.RecType = 'EIOU'
              AND ptc.TranType LIKE '%O%'
              AND eit.wIsVoid = 'N'
        GROUP BY ptc.PokerCentreRID,
                 ptc.AgentCodeIn,
                 ptc.RecType
        UNION
        SELECT ptc.PokerCentreRID,
               ptc.AgentCodeIn,
               SUM(ptc.Amount) AS Amount,
               ptc.RecType
        FROM dbo.PokerCentre AS ptc
        WHERE ptc.RecType = 'CASH'
        GROUP BY ptc.PokerCentreRID,
                 ptc.AgentCodeIn,
                 ptc.RecType
        UNION
        SELECT ptc.PokerCentreRID,
               ptc.AgentCodeIn,
               SUM(ptc.Amount) AS Amount,
               ptc.RecType
        FROM dbo.PokerCentre AS ptc
        WHERE ptc.RecType = 'NOCOMM'
        GROUP BY ptc.PokerCentreRID,
                 ptc.AgentCodeIn,
                 ptc.RecType
        UNION
        SELECT ptc.PokerCentreRID,
               ptc.AgentCodeIn,
               SUM(IIF(ptc.TranType = 'CR', 1, -1) * ptc.Amount) AS Amount, -- 一條龍回POKER碼
               ptc.RecType
        FROM dbo.PokerCentre            AS ptc
        INNER JOIN RollsMary.dbo.mAgent AS ma
            ON ma.wAgentCodeIn = ptc.AgentCodeIn
        WHERE ptc.RecType = 'ECHIP_B'
              AND ptc.TranRefRID = 0
        GROUP BY ptc.PokerCentreRID,
                 ptc.AgentCodeIn,
                 ptc.RecType
        UNION
        SELECT ptc.PokerCentreRID,
               ptc.AgentCodeIn,
               SUM(IIF(ptc.TranType LIKE '%O%', 1, -1) * ptc.Amount) AS Amount, -- 一條龍回POKER碼
               ptc.RecType
        FROM dbo.PokerCentre            AS ptc
        INNER JOIN RollsMary.dbo.mAgent AS ma
            ON ma.wAgentCodeIn = ptc.AgentCodeIn
        WHERE ptc.RecType = 'EIOU'
              AND ptc.TranRefRID = 0
        GROUP BY ptc.PokerCentreRID,
                 ptc.AgentCodeIn,
                 ptc.RecType
    )
    SELECT pc.RowID                                                                                                                 AS PokerCentreRID,
           MAX(IIF(pc.RecType = 'FUND_IN', 1, -1) * pc.Amount)                                                                      AS Amount,           -- 總出碼數(萬)
           MAX(IIF(pc.RecType = 'FUND_IN', 1, -1) * pc.ChipAmt)                                                                     AS ChipAmt,          -- 實出碼數(萬)
           MAX(pc.Amount - pc.ChipAmt)                                                                                              AS CommAmt,          -- 佣金(萬)
           MAX(pc.UpdDT)                                                                                                            AS RollDT,           -- 出碼時間
           pc.CurrCode                                                                                                              AS CurrCode,         -- 貨幣
           ISNULL(SUM(IIF(cr.RecType = 'ECHIP_B', cr.Amount, 0)), 0)                                                                AS ChipBAmt,         -- 存卡
           ISNULL(SUM(IIF(cr.RecType = 'EIOU', cr.Amount, 0)), 0)                                                                   AS IOUAmt,           -- 出M
           ISNULL(SUM(IIF(cr.RecType = 'CASH', cr.Amount, 0)), 0)                                                                   AS CashAmt,          -- 現金
           ISNULL(SUM(IIF(cr.RecType = 'NOCOMM', cr.Amount, 0)), 0)                                                                 AS NoCommAmt,          -- 免佣
           ISNULL(SUM(IIF(cr.RecType = 'ECHIP_B', cr.Amount * (1 - CAST(ISNULL(cashcr.wValue, 0) AS NUMERIC(18, 4)) / 100), 0)), 0) AS ChipBAmtCommRate, -- 存卡
           ISNULL(SUM(IIF(cr.RecType = 'EIOU', cr.Amount * (1 - CAST(ISNULL(ioucr.wValue, 0) AS NUMERIC(18, 4)) / 100), 0)), 0)     AS IOUAmtCommRate,   -- 出M
           ISNULL(SUM(IIF(cr.RecType = 'CASH', cr.Amount * (1 - CAST(ISNULL(cashcr.wValue, 0) AS NUMERIC(18, 4)) / 100), 0)), 0)    AS CashAmtCommRate   -- 現金		   	  
    FROM dbo.PokerCentre              AS pc
    INNER JOIN dbo.PokerAgentRoll     AS par
        ON par.RowID = pc.PokerAgentRollRID
    LEFT JOIN cteResponse             AS cr
        ON cr.PokerCentreRID = pc.RowID
           AND cr.AgentCodeIn = pc.AgentCodeIn
    LEFT JOIN RollsMary.dbo.mSysTable AS ioucr
        ON ioucr.wItemCode = 'POKER_IOU_COMMRATE'
    LEFT JOIN RollsMary.dbo.mSysTable AS cashcr
        ON cashcr.wItemCode = 'POKER_CASH_COMMRATE'
    WHERE pc.ChipAmt > 0
          AND pc.RecStatus = 'T'
          AND par.AgentCodeIn = @pAgentCodeIn
		  AND par.RecStage = 'ACTIVE'
          AND pc.RecType IN ( 'FUND_IN', 'FUND_OUT' )
    GROUP BY pc.RowID,
             pc.CurrCode
    ORDER BY RollDT;
END;




GO
