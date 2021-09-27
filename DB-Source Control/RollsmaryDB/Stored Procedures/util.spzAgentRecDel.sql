SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [util].[spzAgentRecDel]
(
	-- exec spzAgentRecDel 'VV776', '', 'N', 0
	@pAgentCode nvarchar(20),				-- Agent Code		(eg. BB3330 to BW3330)
	@pAgentCodeIn varchar(14),				-- Agent Code		(eg. BB3330 to BW3330)
	@pProcess varchar(1),
	@pRtn int output
)
AS
BEGIN
	--SET NOCOUNT ON 
	--------------------------------------------------------------------------------------------	
	Declare @sAgentCodeIn varchar(14), @sAgentLevel nvarchar(2)
	IF @pAgentCodeIn = ''
	BEGIN
		Select @sAgentCodeIn = wAgentCodeIn From mAgent Where wAgentCode = @pAgentCode And wStatus='A';
	END
	ELSE
	BEGIN
		SET @sAgentCodeIn = @pAgentCodeIn 
	END
	--------------------------------------------------------------------------------------------	
	if @pProcess = 'N' begin		
		select 'AGENT', COUNT(*) from mAgent Where wAgentCodeIn = @sAgentCodeIn having COUNT(*)>0
		UNION ALL
		select 'AGENTPHOTO', COUNT(*) from mAgentPhoto Where wAgentCodeIn=@sAgentCodeIn having COUNT(*)>0
		UNION ALL
		select 'CUST', COUNT(*) from mCustomer Where wAgentCodeIn=@sAgentCodeIn having COUNT(*)>0
		UNION ALL
		select 'CUSTPHOTO', COUNT(*) from mCustomerPhoto Where wRefRid In (select RowID from mCustomer Where wAgentCodeIn=@sAgentCodeIn) having COUNT(*)>0
		UNION ALL
		Select 'ROLL', count(*) FROM (SELECT wAgentCodeIn FROM eRollTran WHERE wAgentCodeIn = @sAgentCodeIn UNION SELECT wAgentCodeIn from arch.vwRollTran AS vrt Where wAgentCodeIn = @sAgentCodeIn) r having COUNT(*)>0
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
		UNION ALL
		Select 'eAgentAccountTypeTran', count(*) from eAgentAccountTypeTran Where wAgentCodeIn = @sAgentCodeIn having COUNT(*)>0		
	end	
	else if @pProcess = 'Y' begin
		Delete from mAgent Where wAgentCodeIn = @sAgentCodeIn
		Delete from mAgentPhoto Where wAgentCodeIn=@sAgentCodeIn
		Delete from mCustomerPhoto Where wRefRid In (select RowID from mCustomer Where wAgentCodeIn=@sAgentCodeIn)
		Delete from mCustomer Where wAgentCodeIn=@sAgentCodeIn
		Delete from eRollTranDtlRatio from eRollTranDtlRatio rr 
			inner join eRollTranDtl rd on rd.RowID=rr.wReferRID 
			inner join eRollTran rt on rt.wTranNo=rd.wTranNo Where rt.wAgentCodeIn = @sAgentCodeIn
		Delete from eRollTranDtl from eRollTranDtl rd
			inner join eRollTran rt on rt.wTranNo=rd.wTranNo Where rt.wAgentCodeIn = @sAgentCodeIn
		Delete from eRollTran Where wAgentCodeIn = @sAgentCodeIn
		--Delete from eIOUTran Where wAgentCodeIn = @sAgentCodeIn
		Delete from eChipTran Where wAgentCodeIn = @sAgentCodeIn
		--Delete from eExpTran Where wAgentCodeIn = @sAgentCodeIn
		--Delete from eSuggestTran Where wAgentCodeIn = @sAgentCodeIn
		--Delete from eBFTran Where wAgentCodeIn = @sAgentCodeIn
		--Delete from eCreditTran Where wAgentCodeIn = @sAgentCodeIn
		--Delete from eIOUPenalty Where wAgentCodeIn = @sAgentCodeIn
		Delete from eSettleItemSet Where wAgentCodeIn = @sAgentCodeIn
		--Delete from eSettleTran Where wAgentCodeIn = @sAgentCodeIn
		--Delete from eSettleTranDtl Where wAgentCodeIn = @sAgentCodeIn
		--Delete from eAgentAccountTypeTran Where wAgentCodeIn = @sAgentCodeIn
	end
	--------------------------------------------------------------------------------------------	
END




GO
