SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentJunketSales_ByRowID] @pRowID BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    WITH cteAllAgentJunketSales AS
    (
	   SELECT
		  eajs.RowID,
		  eajs.wCompNo,
		  eajs.wJunketID,
		  eajs.wAgentCodeIn,
		  eajs.wYearMth,
		  eajs.wRolling,
		  eajs.wWinLoss,
		  eajs.wUpdBy,
		  eajs.wUpdDt
	   FROM dbo.eAgentJunketSales AS eajs
	--    UNION ALL
	--    SELECT
	-- 	  vajs.RowID,
	-- 	  vajs.wCompNo,
	-- 	  vajs.wJunketID,
	-- 	  vajs.wAgentCodeIn,
	-- 	  vajs.wYearMth,
	-- 	  vajs.wRolling,
	-- 	  vajs.wWinLoss,
	-- 	  vajs.wUpdBy,
	-- 	  vajs.wUpdDt
	--    FROM arch.vwAgentJunketSales AS vajs
    )
    SELECT
	   RowID,
	   wCompNo,
	   wJunketID,
	   wAgentCodeIn,
	   wYearMth,
	   wRolling,
	   wWinLoss,
	   wUpdBy,
	   wUpdDt
    FROM cteAllAgentJunketSales
    WHERE RowID = @pRowID;
END;
GO
