SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSPokerTranCapital]
(
    @pPokerTranAgentRollRID AS BIGINT
)
AS
BEGIN
    SET NOCOUNT ON;

    WITH cteData AS
    (
        SELECT parc.SeqNo,
               parc.RecType,
               ISNULL(lui.Title, '')                                      AS LeaveAction,
               SUM(parc.Amt)                                               AS Amt,
               IIF(parc.RecType = 'CAPITAL', pctm.Title, IIF(lui2.RecCode = 'NIL', '', lui2.Title)) AS DisplayType,
			   parc.CrtTimestamp
        FROM dbo.PokerAgentRollCapital AS parc
        LEFT JOIN dbo.LookUpItem AS pctm
            ON pctm.RecCode = parc.AmtType
               AND pctm.RecType = 'SMS_POKER_CAPITAL_TYPE'
        LEFT JOIN dbo.LookUpItem            AS lui
            ON lui.RecCode = parc.LeaveAction
               AND lui.RecType = 'SMS_PIT_LEAVE_ACTION'
        LEFT JOIN dbo.LookUpItem            AS lui2
            ON lui2.RecCode = parc.AmtType
               AND lui2.RecType = 'SMS_PIT_LEAVE_TYPE'
        WHERE parc.PokerTranAgentRollRID = @pPokerTranAgentRollRID
              AND parc.RecStatus = 'A'
              AND
              (
                  (parc.RecType = 'CAPITAL'
                  AND parc.IsAddCapital = 'Y')
                  OR parc.RecType = 'LEAVE'
              )
        GROUP BY parc.SeqNo,
                 parc.RecType,
                 ISNULL(lui.Title, ''),
                 IIF(parc.RecType = 'CAPITAL', pctm.Title, IIF(lui2.RecCode = 'NIL', '', lui2.Title)),
				 parc.CrtTimestamp
    )
    SELECT d.SeqNo,
           d.RecType,
           d.LeaveAction,
           CAST(d.Amt / 10000 AS NUMERIC(18, 4)) AS Amt,
           d.DisplayType
    FROM cteData AS d
    ORDER BY d.RecType,
			 d.CrtTimestamp,
             d.SeqNo;
END;







GO
