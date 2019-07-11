SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spq].[GetExpenseTotalAmount]
	--  exec  [spq].[GetExpenseTotalAmount] '1000010180'
(
	@pAgentCodeIn varchar(14) = ''
	
)
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteAllExpTran AS (
		  SELECT wExpCategory, wAmount, wAgentCodeIn FROM dbo.eExpTran AS eet
		  UNION ALL
		  SELECT wExpCategory, wAmount, wAgentCodeIn FROM arch.vwExpTran AS vet
	)
	SELECT wRowNum = ROW_NUMBER() OVER(ORDER BY eet.wExpCategory), eet.wExpCategory, SUM(eet.wAmount) AS wTotalAmount FROM cteAllExpTran eet 
	WHERE eet.wAgentCodeIn = @pAgentCodeIn GROUP BY eet.wExpCategory;



END
GO
