SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetSettleItemSetIOURateDiff](
/*
/*
OP#21412 計算佣差
	1.佣差 = 戶口的Rate - Base Rate
	2.戶口的Rate = Base Rate + 佣差
但當佣差小于0時,不算佣差, 所以此時的戶口BaseRate 要用戶口的Rate,否則跟實際不符
*/
[dbo].[fnGetSettleItemSetBasicRate]
*/
	@pAgentCodeIn		AS VARCHAR(14),  
	@pAgentCodeIn02		AS VARCHAR(14),
	@pAgentCodeIn10		AS VARCHAR(14), 
	@pCommRate02	    AS DECIMAL(18,4),
	@pCommRate10		AS DECIMAL(18,4),
	@pBaseShareCommRate  AS DECIMAL(18,4),
	@pBaseCommRate10    AS DECIMAL(18,4)

)
RETURNS DECIMAL(18,4)
AS
BEGIN
	DECLARE @sRtnIOURateDiff DECIMAL(18,4),
			@sBase INT = 10000,
			@sBaseRate  DECIMAL(18,4),
			@sAgentRate DECIMAL(18,4);

	SET @sBaseRate =  (CASE WHEN (@pAgentCodeIn10 = @pAgentCodeIn) THEN @pBaseCommRate10 ELSE  0 END + CASE WHEN (@pAgentCodeIn02 = @pAgentCodeIn) THEN @pBaseShareCommRate ELSE 0 END);

	SET @sAgentRate = (CASE WHEN (@pAgentCodeIn10 = @pAgentCodeIn) THEN @pCommRate10 ELSE 0 END + CASE WHEN (@pAgentCodeIn02 = @pAgentCodeIn) THEN @pCommRate02 ELSE 0 END);

	--戶口的Rate = Base Rate + 佣差
	--佣差 = 戶口的Rate - Base Rate
	--但當佣差小于0時,不算佣差
	SET @sRtnIOURateDiff = ISNULL(IIF(@sBaseRate > @sAgentRate, 0,@sAgentRate - @sBaseRate)/ @sBase,0);

	RETURN @sRtnIOURateDiff;
				/*		ISNULL((CASE WHEN (esis.wAgentCodeIn10 = esis.wAgentCodeIn) THEN csis.wCommRate10 ELSE  0 END + CASE WHEN (esis.wAgentCodeIn02 = esis.wAgentCodeIn) THEN csis.wShareCommRate ELSE 0 END) / @sBase, 0) AS wBasicRate1,

					ISNULL(((CASE WHEN (esis.wAgentCodeIn10 = esis.wAgentCodeIn) THEN esis.wCommRate10 ELSE 0 END + CASE WHEN (esis.wAgentCodeIn02 = esis.wAgentCodeIn) THEN esis.wCommRate02 ELSE 0 END) - 
							(CASE WHEN (esis.wAgentCodeIn10 = esis.wAgentCodeIn) THEN csis.wCommRate10 ELSE  0 END + CASE WHEN (esis.wAgentCodeIn02 = esis.wAgentCodeIn) THEN csis.wShareCommRate ELSE 0 END)) / @sBase, 0) AS wIOURateDiff*/


END
GO
