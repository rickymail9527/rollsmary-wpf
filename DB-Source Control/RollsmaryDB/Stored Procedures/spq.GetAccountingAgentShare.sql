SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create  PROCEDURE [spq].[GetAccountingAgentShare]
    (
      -- exec [spq].[GetAccountingAgentShare] ''	
      @pAgentCodeIn VARCHAR(14)		-- AgentCodeIn	
    )
AS
    BEGIN
        SET NOCOUNT ON;

        WITH    cteAgentBal
                  AS ( SELECT   wAgentCodeIn ,
                                SUM(wCapitalAmt) AS wCapitalAmt
                       FROM     dbo.mAgentBal
                       WHERE    wCurrCode = 'HKD'
                       GROUP BY wAgentCodeIn
                     )
            SELECT  a.wAgentCodeIn ,
                    a.wAgentCode ,
                    a.wAgentCode_Old ,
                    a.wAgentCode_Src ,
                    a.wEName AS wAgentEName ,
                    a.wCName AS wAgentCName ,
                    a.wAgentCode_Display
            FROM    dbo.mAgent a WITH ( NOLOCK )
                    INNER JOIN cteAgentBal bal ON bal.wAgentCodeIn = a.wAgentCodeIn
            WHERE   ( a.wAgentCodeIn = @pAgentCodeIn
                      OR @pAgentCodeIn = ''
                    )
                    AND a.wStatus = 'A'
                    AND a.wType = 'AGENT'
                    AND bal.wCapitalAmt >= 5000000;

    END;
GO
