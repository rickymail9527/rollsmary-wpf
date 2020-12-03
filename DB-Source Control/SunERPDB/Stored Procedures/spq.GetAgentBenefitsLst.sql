SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentBenefitsLst]
	/*
	版面: 查數易-禮遇清單
	2020-06-09 OP#38618,[新會籍] 禮遇清單新增兌換日期

	exec [spq].[GetAgentBenefits] '4000029818'
	*/

	@pAgentCodeIn	VARCHAR(14) = ''
AS
BEGIN
   SET NOCOUNT ON;

	DECLARE 
    @sAgentCodeIn VARCHAR(14) = @pAgentCodeIn	

	SELECT [RowID], [CrtTimestamp], [AgentCodeIn], [ImportRid], [ConditionValue], [BenefitCategory], [BenefitTypeName], 
	       [BenefitTypeIconUrl], [CountTotal], [CountUnused], [CountExchanging], [CountExchanged], [UsedTime], [RecStatus], [UpdDT]
	FROM  SUNERP_Warehouse.dbo.AgentBenefits
	WHERE AgentCodeIn = @sAgentCodeIn
		AND RecStatus = 'A'
	
END
GO