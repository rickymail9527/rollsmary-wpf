SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [util].[RecalTurnoverTranAmt]
    @pXMLSessionID  XML = NULL
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @vRouteSession TABLE(RowID VARCHAR(50) PRIMARY KEY);

        IF @pXMLSessionID IS NOT NULL
        BEGIN
            INSERT INTO @vRouteSession(RowID)
            SELECT DISTINCT tmp.RowID FROM (
                SELECT RowID = T.tmp.value('@SessionID', 'VARCHAR(50)')
                FROM @pXMLSessionID.nodes('DataSet/Record') T(tmp)
            ) AS tmp WHERE NULLIF(tmp.RowID, '') IS NOT NULL;
        END;

        WITH tTurnoverTranBetHist AS (
            SELECT ttb.RouteSessionID,
                   TotalAmt = SUM(ttb.BetAmt), -- 投注額
                   WinLossAmt = SUM((CASE ttb.Result WHEN 'WIN' THEN 1 WHEN 'LOSS' THEN -1 ELSE 0 END ) * ttb.BetAmt) -- 輸贏數
            FROM dbo.TurnoverTranBetHist ttb
            WHERE ttb.[Status] = 'A'
            GROUP BY ttb.RouteSessionID
        )

        UPDATE tt
        SET TotalAmt = ttb.TotalAmt,
            WinLossAmt = ttb.WinLossAmt
        FROM dbo.TurnoverTran tt
        INNER JOIN tTurnoverTranBetHist ttb ON ttb.RouteSessionID = tt.RouteSessionID
        LEFT JOIN @vRouteSession vrs ON vrs.RowID = tt.RouteSessionID
        WHERE tt.[Status] = 'A'
            AND (@pXMLSessionID IS NULL OR vrs.RowID IS NOT NULL);
    END
GO
