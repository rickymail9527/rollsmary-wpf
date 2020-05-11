SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/**** REPORT > Poker玩家出碼及上下數報表 ****/
CREATE PROCEDURE [spq].[GetRptPokerAgentRollAndWinLoss]
(
    @pAgentCodeIn VARCHAR(14) = '',
    @pFmDate      DATETIME2,
    @pToDate      DATETIME2,
    @pCompNo      INT,
    @pCageCodeIn  VARCHAR(14),
    @pCurrCode    VARCHAR(3) = ''
)
AS
--DECLARE
--	 @pAgentCodeIn VARCHAR(14)='',
--	  @pFmDate DATETIME2 = '2019-07-01',
--	  @pToDate DATETIME2 = NULL,
--	  @pCompNo	INT = 90,
--	  @pCageCodeIn VARCHAR(14) = '9000000001',
--	  @pCurrCode VARCHAR(3)='HKD'

BEGIN


    ;WITH cteEIOU AS (
	             SELECT ptc.PokerAgentRollRID,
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
             GROUP BY ptc.PokerAgentRollRID,
                      ptc.AgentCodeIn,
                      ptc.RecType
	),cteCash as(
	   SELECT ptc.PokerAgentRollRID,
                    ptc.AgentCodeIn,
                    SUM(ptc.Amount) AS Amount,
                    ptc.RecType
             FROM dbo.PokerCentre AS ptc
             WHERE ptc.RecType = 'CASH'
             GROUP BY ptc.PokerAgentRollRID,
                      ptc.AgentCodeIn,
                      ptc.RecType	
	),cteEChipB AS(
		SELECT ptc.PokerAgentRollRID,
						ptc.AgentCodeIn,
						SUM(ptc.Amount) AS Amount,
						ptc.RecType
				 FROM dbo.PokerCentre                     AS ptc
				 INNER JOIN RollsMary.dbo.eTransferCentre AS etc
					 ON etc.wGuid = ptc.UUID
				 WHERE ptc.RecType = 'ECHIP_B'
					   AND ISNULL(etc.wRollBackGuid, '') = ''
				 GROUP BY ptc.PokerAgentRollRID,
						  ptc.AgentCodeIn,
						  ptc.RecType	
	),cteNoComm AS(
		  SELECT ptc.PokerAgentRollRID,
                    ptc.AgentCodeIn,
                    SUM(ptc.Amount) AS Amount,
                    ptc.RecType
             FROM dbo.PokerCentre AS ptc
             WHERE ptc.RecType = 'NOCOMM'
             GROUP BY ptc.PokerAgentRollRID,
                      ptc.AgentCodeIn,
                      ptc.RecType	
	),
	ctePokerCentre AS
     (
         SELECT pc.PokerAgentRollRID,
                SUM(IIF(pc.RecType = 'FUND_IN', 1, -1) * pc.Amount)                                                          AS Amount,  -- 總出碼數(萬)
                SUM(IIF(pc.RecType = 'FUND_IN', 1, -1) * pc.ChipAmt)                                                         AS ChipAmt, -- 實出碼數(萬) FROM dbo.PokerCentre  pc
                ISNULL(eiou.Amount, 0)                                                                                       AS EiouAmt,
                ISNULL(cash.Amount, 0) + ISNULL(echipb.Amount, 0)                                                            AS CashAmt,
                ISNULL(nocomm.Amount, 0)                                                                                     AS NocommAmt,
                (SUM(IIF(pc.RecType = 'FUND_IN', 1, -1) * pc.Amount) - SUM(IIF(pc.RecType = 'FUND_IN', 1, -1) * pc.ChipAmt)) AS CommAmt
         FROM dbo.PokerCentre          AS pc
         INNER JOIN dbo.PokerAgentRoll AS par  ON par.RowID = pc.PokerAgentRollRID
         LEFT JOIN cteEIOU  AS eiou   ON eiou.PokerAgentRollRID = pc.PokerAgentRollRID AND eiou.AgentCodeIn = pc.AgentCodeIn
         LEFT JOIN cteCash  AS cash  ON cash.PokerAgentRollRID = pc.PokerAgentRollRID  AND cash.AgentCodeIn = pc.AgentCodeIn
         LEFT JOIN cteEChipB AS echipb ON echipb.PokerAgentRollRID = pc.PokerAgentRollRID AND echipb.AgentCodeIn = pc.AgentCodeIn
         LEFT JOIN cteNoComm AS nocomm ON nocomm.PokerAgentRollRID = pc.PokerAgentRollRID AND nocomm.AgentCodeIn = pc.AgentCodeIn
         WHERE par.StartDT > @pFmDate  AND 
			   par.EndDT < @pToDate    AND
               (par.CompNo = @pCompNo OR ISNULL(@pCompNo, 0) = 0) AND
               (par.CageCodeIn = @pCageCodeIn OR ISNULL(@pCageCodeIn, '') = '') AND 
			   par.CurrCode = ISNULL(@pCurrCode, 'HKD')  AND
               (par.AgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn, '') = '') AND 
			   pc.RecStatus = 'T' AND 
			   pc.RecType IN ( 'FUND_IN' )AND 
			   pc.TranType = ''
         GROUP BY pc.PokerAgentRollRID,
                  pc.CurrCode,
                  eiou.Amount,
                  cash.Amount,
                  nocomm.Amount,
                  echipb.Amount
     ),
          ctePokerAgentRollWinLoss AS
     (
         SELECT pc.PokerAgentRollRID                                             AS PokerAgentRollRID,
                ISNULL(SUM(CASE WHEN parc.RecType = 'CAPITAL' THEN parc.Amt ELSE 0 END),0) AS CapitalAmt,
                ISNULL(SUM(CASE WHEN parc.RecType = 'LEAVE' THEN parc.Amt ELSE 0 END),0)   AS LeaveAmt
         FROM ctePokerCentre                  AS pc
         LEFT JOIN dbo.PokerTranAgentRoll    AS ptar
             ON ptar.PokerAgentRollRID = pc.PokerAgentRollRID
                AND ptar.RecStatus <> 'S'
         left JOIN dbo.PokerAgentRollCapital AS parc
             ON parc.PokerAgentRollRID = pc.PokerAgentRollRID
                AND parc.PokerTranAgentRollRID = ptar.RowID
                AND parc.RecStatus = 'A'
         GROUP BY pc.PokerAgentRollRID
     )
    SELECT parw.PokerAgentRollRID,
           par.AgentCodeIn,
           ma.wAgentCode                   AS AgentCode,
           ma.wAgentCode_Display           AS AgentCode_Display,
           ma.wCName                       AS AgentCName,
           par.StartDT,
           par.EndDT,
           ctepc.Amount,
           ctepc.ChipAmt,
           ctepc.EiouAmt,
           ctepc.CashAmt,
           ctepc.NocommAmt,
           ctepc.CommAmt,
           parw.CapitalAmt,
           parw.LeaveAmt,
           parw.LeaveAmt - parw.CapitalAmt AS WinLossAmt,
           par.CompNo,
           mcomp.wCName                    AS CompanyName,
           par.CageCodeIn,
           mc.wCName                       AS CageName
    FROM ctePokerAgentRollWinLoss     AS parw
    INNER JOIN ctePokerCentre         AS ctepc
        ON ctepc.PokerAgentRollRID = parw.PokerAgentRollRID
    INNER JOIN dbo.PokerAgentRoll     AS par
        ON par.RowID = parw.PokerAgentRollRID
    INNER JOIN RollsMary.dbo.mAgent   AS ma
        ON ma.wAgentCodeIn = par.AgentCodeIn
    INNER JOIN RollsMary.dbo.mCage    AS mc
        ON mc.wCageCodeIn = par.CageCodeIn
    INNER JOIN RollsMary.dbo.mCompany AS mcomp
        ON mcomp.wCompNo = par.CompNo
    WHERE par.RecStatus = 'T'
          AND par.RecStage = 'TERM';

END;





GO
