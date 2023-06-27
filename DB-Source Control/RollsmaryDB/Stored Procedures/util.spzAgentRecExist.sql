SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzAgentRecExist]
(
    --2020-06-24, OP#29498, eSettleItemSet 改為用 eSettleItemSetV2

	@pAgentCode nvarchar(20),				-- Agent Code		(eg. BB3330 to BW3330)
	@pAgentCodeIn varchar(14),				-- Agent Code		(eg. BB3330 to BW3330)
	@pRtn int output
)
AS
BEGIN
	SET NOCOUNT ON 
	--------------------------------------------------------------------------------------------	
	Declare @sAgentCodeIn varchar(14), @sAgentLevel nvarchar(2)
	IF @pAgentCodeIn = ''
	BEGIN
		Select @sAgentCodeIn = wAgentCodeIn From dbo.mAgent Where wAgentCode = @pAgentCode;
	END
	ELSE
	BEGIN
		SET @sAgentCodeIn = @pAgentCodeIn
	END
	--------------------------------------------------------------------------------------------	
	Select 'ROLL', count(*) from (SELECT wAgentCodeIn FROM dbo.eRollTran WHERE wAgentCodeIn = @sAgentCodeIn UNION SELECT vrt.wAgentCodeIn from arch.vwRollTran AS vrt Where vrt.wAgentCodeIn = @sAgentCodeIn) r having COUNT(*)>0
	UNION ALL
	Select 'IOU', count(*) from (SELECT wAgentCodeIn FROM dbo.eIOUTran AS eit Where wAgentCodeIn = @sAgentCodeIn UNION ALL SELECT wAgentCodeIn FROM arch.vwIOUTran AS vit Where wAgentCodeIn = @sAgentCodeIn) iou having COUNT(*)>0
	UNION ALL
	Select 'CHIP', count(*) from (SELECT wAgentCodeIn FROM dbo.eChipTran AS eit Where wAgentCodeIn = @sAgentCodeIn UNION ALL SELECT wAgentCodeIn FROM arch.vwChipTran AS vit Where wAgentCodeIn = @sAgentCodeIn) ct having COUNT(*)>0
	UNION ALL
	Select 'EXP', count(*) from (SELECT wAgentCodeIn FROM dbo.eExpTran AS eit Where wAgentCodeIn = @sAgentCodeIn UNION ALL SELECT wAgentCodeIn FROM arch.vwExpTran AS vit Where wAgentCodeIn = @sAgentCodeIn) et having COUNT(*)>0
	UNION ALL
	Select 'SUGGEST', count(*) from (SELECT wAgentCodeIn FROM dbo.eSuggestTran AS eit Where wAgentCodeIn = @sAgentCodeIn /*UNION ALL SELECT wAgentCodeIn FROM arch.vwSuggestTran AS vit Where wAgentCodeIn = @sAgentCodeIn*/) st having COUNT(*)>0
	UNION ALL
	Select 'BFTRAN', count(*) from (SELECT wAgentCodeIn FROM dbo.eBFTran AS eit Where wAgentCodeIn = @sAgentCodeIn UNION ALL SELECT wAgentCodeIn FROM arch.vwBFTran AS vit Where wAgentCodeIn = @sAgentCodeIn) bt having COUNT(*)>0
	UNION ALL
	Select 'CREDIT', count(*) from (SELECT wAgentCodeIn FROM dbo.eCreditTran AS eit Where wAgentCodeIn = @sAgentCodeIn UNION ALL SELECT wAgentCodeIn FROM arch.vwCreditTran AS vit Where wAgentCodeIn = @sAgentCodeIn) ct having COUNT(*)>0
	UNION ALL
	Select 'PENALTY', count(*) from (SELECT wAgentCodeIn FROM dbo.eIOUPenalty AS eit Where wAgentCodeIn = @sAgentCodeIn UNION ALL SELECT wAgentCodeIn FROM arch.vwIOUPenalty AS vit Where wAgentCodeIn = @sAgentCodeIn) ioup having COUNT(*)>0
	UNION ALL
	Select 'SETTLESET', count(*) from (SELECT wAgentCodeIn FROM dbo.eSettleItemSetV2 AS eit Where wAgentCodeIn = @sAgentCodeIn UNION ALL SELECT wAgentCodeIn FROM arch.vwSettleItemSetV2 AS vit Where wAgentCodeIn = @sAgentCodeIn) sis having COUNT(*)>0
	UNION ALL
	Select 'SETTLETRAN', count(*) from (SELECT wAgentCodeIn FROM dbo.eSettleTran AS eit Where wAgentCodeIn = @sAgentCodeIn UNION ALL SELECT wAgentCodeIn FROM arch.vwSettleTran AS vit Where wAgentCodeIn = @sAgentCodeIn) st having COUNT(*)>0
	UNION ALL
	Select 'SETTLETRANDtl', count(*) from (SELECT wAgentCodeIn FROM dbo.eSettleTranDtl AS eit Where wAgentCodeIn = @sAgentCodeIn or wDnAgentCodeIn = @sAgentCodeIn UNION ALL SELECT wAgentCodeIn FROM arch.vwSettleTranDtl AS vit WHERE wAgentCodeIn = @sAgentCodeIn or wDnAgentCodeIn = @sAgentCodeIn) std having COUNT(*)>0
	--------------------------------------------------------------------------------------------	
END




GO
