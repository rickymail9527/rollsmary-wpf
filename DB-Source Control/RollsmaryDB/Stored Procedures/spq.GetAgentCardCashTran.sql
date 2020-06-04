SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentCardCashTran] @pCardCodeIn VARCHAR(14)
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH cteAllACCT AS
    (
	--    SELECT
	-- 	  vacct.RowID,
	-- 	  vacct.wBal,
	-- 	  vacct.wCardCodeIn,
	-- 	  vacct.wCashInAmt,
	-- 	  vacct.wTxNo,
	-- 	  vacct.wUpdBy,
	-- 	  vacct.wUpdDt,
	-- 	  vacct.wCurDateTime
	--    FROM arch.vwAgentCardCashTran AS vacct
	--    WHERE vacct.wCardCodeIn = @pCardCodeIn
	--    UNION ALL
	   SELECT
		  eacct.RowID,
		  eacct.wBal,
		  eacct.wCardCodeIn,
		  eacct.wCashInAmt,
		  eacct.wTxNo,
		  eacct.wUpdBy,
		  eacct.wUpdDt,
		  eacct.wCurDateTime
	   FROM dbo.eAgentCardCashTran AS eacct
	   WHERE eacct.wCardCodeIn = @pCardCodeIn
    )
    SELECT
	   ac.RowID,
	   ac.wCurDateTime,
	   ac.wCashInAmt,
	   ac.wBal,
	   ac.wTxNo,
	   ac.wUpdBy,
	   u.wCName AS wUpdCName,
	   ac.wUpdDt
    FROM cteAllACCT ac
    INNER JOIN mUsr u WITH (NOLOCK) ON ac.wUpdBy = u.RowID
    WHERE wCardCodeIn = @pCardCodeIn
    ORDER BY wCurDateTime DESC;

END;
GO
