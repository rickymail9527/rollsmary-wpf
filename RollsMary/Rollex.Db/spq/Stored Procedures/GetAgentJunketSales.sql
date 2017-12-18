CREATE PROCEDURE [spq].[GetAgentJunketSales]
	@pAgentCodeIn VARCHAR(14),
	@pPageNum		AS int,
	@pPageSize		AS int
AS
BEGIN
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
  FROM [dbo].[eAgentJunketSales] AS a LEFT JOIN 
		[dbo].[mJunket] AS j ON a.wJunketID = j.RowID
	WHERE a.wAgentCodeIn = @pAgentCodeIn
	ORDER BY a.wYearMth DESC,a.RowID
	OFFSET @pPageSize * (@pPageNum - 1) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
END
