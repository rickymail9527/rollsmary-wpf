SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentCardCreditTran_ByCardCodeIn]
	@pCardCodeIn varchar(14),
	@pYear varchar(4),
	@pMonth varchar(2)
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteAllACCreditTran AS (
	--    SELECT
	-- 	  vacct.RowID,
	-- 	  vacct.wCreditAmt,
	-- 	  vacct.wCardCodeIn,
	-- 	  vacct.wYear,
	-- 	  vacct.wMonth,
	-- 	  vacct.wUpdDt,
	-- 	  vacct.wUpdBy
	--    FROM arch.vwAgentCardCreditTran AS vacct
	--    WHERE wYear = @pYear
	-- 	    AND wMonth = @pMonth
	-- 	    AND wCardCodeIn = @pCardCodeIn
	--    UNION ALL
	   SELECT
		  eacct.RowID,
		  eacct.wCreditAmt,
		  eacct.wCardCodeIn,
		  eacct.wYear,
		  eacct.wMonth,
		  eacct.wUpdDt,
		  eacct.wUpdBy
	   FROM dbo.eAgentCardCreditTran AS eacct
	   WHERE wYear = @pYear
		    AND wMonth = @pMonth
		    AND wCardCodeIn = @pCardCodeIn
	)
	SELECT
		RowID,
		wCardCodeIn,
		wYear,
		wMonth,
		wCreditAmt,
		wUpdBy,
		wUpdDt
	FROM
		cteAllACCreditTran		
	--WHERE 
	--	wYear = @pYear
	--	and wMonth = @pMonth
	--	and wCardCodeIn = @pCardCodeIn
			
END

GO
