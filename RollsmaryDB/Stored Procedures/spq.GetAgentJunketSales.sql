SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentJunketSales]
	@pAgentCodeIn VARCHAR(14),
	@pPageNum		AS int,
	@pPageSize		AS int
AS
BEGIN
    WITH cteAllAgentJunketSales AS (
	   SELECT 
		  eajs.RowID,
		  eajs.wYearMth,
		  eajs.wWinLoss,
		  eajs.wRolling,
		  eajs.wJunketID,
		  eajs.wAgentCodeIn
	   FROM dbo.eAgentJunketSales AS eajs
	--    UNION ALL
	--    SELECT
	-- 	  vajs.RowID,
	-- 	  vajs.wYearMth,
	-- 	  vajs.wWinLoss,
	-- 	  vajs.wRolling,
	-- 	  vajs.wJunketID,
	-- 	  vajs.wAgentCodeIn
	--    FROM arch.vwAgentJunketSales AS vajs
    )
	SELECT 
	   a.RowID
      --,a.wCompNo
      --,a.wJunketID
      --,a.wAgentCodeIn
      ,a.wYearMth
      ,a.wRolling
      ,a.wWinLoss
      --,a.wUpdBy
      --,a.wUpdDt
	  ,j.wCName AS wJunketCName
  FROM cteAllAgentJunketSales AS a LEFT JOIN 
		dbo.mJunket AS j ON a.wJunketID = j.RowID
	WHERE a.wAgentCodeIn = @pAgentCodeIn
	ORDER BY a.wYearMth DESC,a.RowID
	OFFSET @pPageSize * (@pPageNum - 1) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
END
GO
