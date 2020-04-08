SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[spzAgentReplace]
(
	@pAgentCodeInOld varchar(14),				-- Agent Code (Old)
	@pAgentCodeInNew varchar(14),				-- Agent Code (New)
	@pRtn int output
)
AS
BEGIN
	SET NOCOUNT ON 
	--------------------------------------------------------------------------------------------	
	Update eRollTran Set wAgentCodeIn = @pAgentCodeInNew Where wAgentCodeIn = @pAgentCodeInOld
	Update eIOUTran Set wAgentCodeIn = @pAgentCodeInNew Where wAgentCodeIn = @pAgentCodeInOld
	Update eChipTran Set wAgentCodeIn = @pAgentCodeInNew Where wAgentCodeIn = @pAgentCodeInOld
	Update eExpTran Set wAgentCodeIn = @pAgentCodeInNew Where wAgentCodeIn = @pAgentCodeInOld
	Update eSuggestTran Set wAgentCodeIn = @pAgentCodeInNew Where wAgentCodeIn = @pAgentCodeInOld
	Update eBFTran Set wAgentCodeIn = @pAgentCodeInNew Where wAgentCodeIn = @pAgentCodeInOld
	Update eCreditTran Set wAgentCodeIn = @pAgentCodeInNew Where wAgentCodeIn = @pAgentCodeInOld
	Update eIOUPenalty Set wAgentCodeIn = @pAgentCodeInNew Where wAgentCodeIn = @pAgentCodeInOld
	--Update eSettleItemSet Set wAgentCodeIn = @pAgentCodeInNew Where wAgentCodeIn = @pAgentCodeInOld
	Update eSettleTranDtl Set wAgentCodeIn = @pAgentCodeInNew Where wAgentCodeIn = @pAgentCodeInOld
	Update eSettleTranDtl Set wDnAgentCodeIn = @pAgentCodeInNew Where wDnAgentCodeIn = @pAgentCodeInOld
	Update eSettleTran Set wAgentCodeIn = @pAgentCodeInNew Where wAgentCodeIn = @pAgentCodeInOld
	--------------------------------------------------------------------------------------------	
END




GO
