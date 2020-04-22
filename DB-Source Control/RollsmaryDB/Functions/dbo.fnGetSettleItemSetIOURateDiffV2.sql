SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetSettleItemSetIOURateDiffV2](
/*
select [dbo].[fnGetSettleItemSetIOURateDiffV2]('1000031592','','1000031592','',0,130,0,90,20)
OP#21412 計算佣差
	1.佣差 = 戶口的Rate - Base Rate
	2.戶口的Rate = Base Rate + 佣差
但當佣差小于0時,不算佣差, 所以此時的戶口BaseRate 要用戶口的Rate,否則跟實際不符
2018-10-04 Logic 修改 1.不論任何AGENT, 果個AGENT只要有股本係我地公司,我地就用佢的佣金SETTING 同 公司DEFAULT (股東+代理)佣金設定 黎COMPARE,2.其他CASE 就用佢的佣金SETTING 同 公司DEFAULT (代理)佣金設定 黎COMPARE
2018-10-02 如果AGENTCODEIN = AGENTCODEIN03 , 需要當做股東看, 所以對扣時LOGIC 都要看公司DEFAULT 的股東欄
并且要Agent自己的佣金要取wCommRate03

*/

	@pAgentCodeIn		AS VARCHAR(14),  
	@pAgentCodeIn02		AS VARCHAR(14),
	@pAgentCodeIn03		AS VARCHAR(14),
	@pAgentCodeIn10		AS VARCHAR(14), 
	@pAgentCodeInCapital AS VARCHAR(14),--1.有股本時@pAgentCodeInCapital IS NOT NULL, @sBaseRate要用@pBaseShareCommRate, 2.沒有股本(@pAgentCodeInCapital IS NULL) @sBaseRate用@pBaseCommRate10
	@pCommRate02	    AS DECIMAL(18,4),
	@pCommRate03	    AS DECIMAL(18,4),
	@pCommRate10		AS DECIMAL(18,4),
	@pBaseShareCommRate  AS DECIMAL(18,4),
	@pBaseCommRate10    AS DECIMAL(18,4)

)
RETURNS DECIMAL(18,6)
AS
BEGIN
	DECLARE @sRtnIOURateDiff DECIMAL(18,6),
			@sBase INT = 10000,
			@sBaseRate  DECIMAL(18,6),
			@sAgentRate DECIMAL(18,6);

	--SET @sBaseRate =  (CASE WHEN (@pAgentCodeIn10 = @pAgentCodeIn) THEN @pBaseCommRate10 ELSE  0 END + 
		--				CASE WHEN (@pAgentCodeIn02 = @pAgentCodeIn) OR (@pAgentCodeIn03 = @pAgentCodeIn)  THEN @pBaseShareCommRate ELSE 0 END);

	--2018-10-04 Logic 修改 1.不論任何AGENT, 果個AGENT只要有股本係我地公司,我地就用佢的佣金SETTING 同 公司DEFAULT (股東+代理)佣金設定 黎COMPARE,2.其他CASE 就用佢的佣金SETTING 同 公司DEFAULT (代理)佣金設定 黎COMPARE
	SET @sBaseRate = CASE WHEN @pAgentCodeInCapital IS NOT NULL THEN @pBaseShareCommRate ELSE @pBaseCommRate10 END;
	

	SET @sAgentRate = (CASE WHEN (@pAgentCodeIn10 = @pAgentCodeIn) THEN @pCommRate10 ELSE 0 END +
					  CASE WHEN (@pAgentCodeIn02 = @pAgentCodeIn) THEN @pCommRate02 ELSE 0 END +
					  CASE WHEN (@pAgentCodeIn03 = @pAgentCodeIn) THEN @pCommRate03 ELSE 0 END);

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
