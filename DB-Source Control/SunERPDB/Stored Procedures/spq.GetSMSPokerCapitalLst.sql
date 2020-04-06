SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSPokerCapitalLst]
(@pPokerAgentRollRID AS BIGINT)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT parc.RowID,
           parc.PokerAgentRollRID,
           parc.PokerTranAgentRollRID,
		   ptar.CustCName,
		   ptar.CustNickName,
           parc.SeqNo,
           parc.CrtTimestamp,
           parc.RecType,
           parc.LeaveAction,
           ISNULL(ca.Title, '')                              AS LeaveActionStr,
           parc.Amt,
           parc.AmtType,
           IIF(parc.RecType = 'CAPITAL', ct.Title, lt.Title) AS AmtTypeStr,
           parc.IsAddCapital,
           parc.RecStatus,
           parc.UpdBy,
           parc.UpdDT,
           parc.VoidBy,
           parc.VoidDT
    FROM dbo.PokerAgentRollCapital    AS parc
    INNER JOIN dbo.PokerTranAgentRoll AS ptar
        ON ptar.RowID = parc.PokerTranAgentRollRID
    LEFT JOIN dbo.LookUpItem          AS ct
        ON ct.RecType = 'SMS_POKER_CAPITAL_TYPE'
           AND ct.RecCode = parc.AmtType
           AND parc.RecType = 'CAPITAL'
    LEFT JOIN dbo.LookUpItem          AS lt
        ON lt.RecType = 'SMS_POKER_LEAVE_TYPE'
           AND lt.RecCode = parc.AmtType
           AND parc.RecType = 'LEAVE'
    LEFT JOIN dbo.LookUpItem          AS ca
        ON ca.RecType = 'SMS_POKER_LEAVE_ACTION'
           AND ca.RecCode = parc.LeaveAction
           AND parc.RecType = 'LEAVE'
    WHERE parc.PokerAgentRollRID = @pPokerAgentRollRID
          AND parc.RecStatus = 'A'
		  AND ptar.RecStatus = 'T'
    ORDER BY ptar.StartDT,
             parc.UpdDT,
             parc.SeqNo;
END;


GO
