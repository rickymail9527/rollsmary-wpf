SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create PROCEDURE  [test].[UO_GetAgentCardBal_Old]
(	
	/*
		Global Chip Balance
	*/
	
	-- exec apiGet.UO_GetAgentCardBal '1000010180'
	
	@pAgentCodeIn	VARCHAR(14)			-- AgentCodeIn		

)
AS
BEGIN
	SET NOCOUNT ON
	declare @sStoreCashChipBal numeric(18,4)
	--declare @sHoldChipBal numeric(18,4)
	-- dbml
	/*
	Select 	cast(0 as numeric(18,4)) as wStoreCashChipBal
			--,
			--cast(0 as numeric(18,4)) as wHoldChipBal
	return 
	*/
	DECLARE @sRtnList AS TABLE
	(
		wStoreCashChipBal numeric(18,4)
	)

	if Not Exists (Select wAgentCodeIn from mAgentBal with (nolock) where wAgentCodeIn  = @pAgentCodeIn)
	begin
		Select * from @sRtnList 
		return 
	end 
	;with cteBalance as (
		SELECT 	wAgentCodeIn, 
        	wStoreCashChip = SUM(wStoreCashChip * ISNULL(cp.wFxRate, 1))
			--, 
            --wHoldChipAmt = SUM(wHoldChipAmt * ISNULL(cp.wFxRate, 1)) 
		FROM 
        	mAgentBal ab WITH (NOLOCK)
        LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON ab.wCurrCode = cp.wCurr 
		INNER JOIN 
			dbo.mCompany mc WITH (NOLOCK) ON ab.wCompNo = mc.wCompNo 
        WHERE 
        	wAgentCodeIn = @pAgentCodeIn 
		GROUP BY 
        	wAgentCodeIn
	)
	Select @sStoreCashChipBal =wStoreCashChip
			-- ,
			--@sHoldChipBal =wHoldChipAmt 
	from cteBalance 
	
	Select 	round(isnull(@sStoreCashChipBal,0),0) as wStoreCashChipBal
			--,
			--isnull(@sHoldChipBal,0) as wHoldChipBal

	return


END
GO
