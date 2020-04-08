SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [util].[spzAgentRecExist]
(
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
		Select @sAgentCodeIn = wAgentCodeIn From mAgent Where wAgentCode = @pAgentCode;
	END
	ELSE
	BEGIN
		SET @sAgentCodeIn = @pAgentCodeIn 
	END
	--------------------------------------------------------------------------------------------	
	Select 'ROLL', count(*) from (SELECT wAgentCodeIn FROM eRollTran WHERE wAgentCodeIn = @sAgentCodeIn UNION SELECT wAgentCodeIn from arch.vwRollTran AS vrt Where wAgentCodeIn = @sAgentCodeIn) r having COUNT(*)>0
	UNION ALL
	Select 'IOU', count(*) from eIOUTran Where wAgentCodeIn = @sAgentCodeIn having COUNT(*)>0
	UNION ALL
	Select 'CHIP', count(*) from eChipTran Where wAgentCodeIn = @sAgentCodeIn having COUNT(*)>0
	UNION ALL
	Select 'EXP', count(*) from eExpTran Where wAgentCodeIn = @sAgentCodeIn having COUNT(*)>0
	UNION ALL
	Select 'SUGGEST', count(*) from eSuggestTran Where wAgentCodeIn = @sAgentCodeIn having COUNT(*)>0
	UNION ALL
	Select 'BFTRAN', count(*) from eBFTran Where wAgentCodeIn = @sAgentCodeIn having COUNT(*)>0
	UNION ALL
	Select 'CREDIT', count(*) from eCreditTran Where wAgentCodeIn = @sAgentCodeIn having COUNT(*)>0
	UNION ALL
	Select 'PENALTY', count(*) from eIOUPenalty Where wAgentCodeIn = @sAgentCodeIn having COUNT(*)>0
	UNION ALL
	Select 'SETTLESET', count(*) from eSettleItemSet Where wAgentCodeIn = @sAgentCodeIn having COUNT(*)>0
	UNION ALL
	Select 'SETTLETRAN', count(*) from eSettleTran Where wAgentCodeIn = @sAgentCodeIn having COUNT(*)>0
	UNION ALL
	Select 'SETTLETRANDtl', count(*) from eSettleTranDtl Where wAgentCodeIn = @sAgentCodeIn or 
			wDnAgentCodeIn = @sAgentCodeIn having COUNT(*)>0
	--------------------------------------------------------------------------------------------	
END




GO
