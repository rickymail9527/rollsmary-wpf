SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create PROCEDURE  [test].[UO_GetAgentCardBal]
(	
	/*
		Global Chip Balance
	*/
	
	--exec apiGet.UO_GetAgentCardBal '1000010180'
	--exec test.UO_GetAgentCardBal '1000010180'

	@pAgentCodeIn	VARCHAR(14),			-- AgentCodeIn		
	@pYearMth	varchar(6)=''

)
AS
BEGIN
	SET NOCOUNT ON
	declare @sStoreCashChipBal numeric(18,4)
	declare @sCompShiftDate datetime
	if isnull(@pYearMth,'')=''
	begin
		Select  Top 1	
			@sCompShiftDate= wDate 
		from 
			eCompShift where wCompNo=10 order by wDate desc
		
		Select 
			@pYearMth=wYear+wMonth 
		from 
			mSettlePeriod 
		where 
			wCompNo =10 
			and @sCompShiftDate between wStartDate and wEndDate
	end
	--select @pYearMth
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
	/*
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
	*/
	;with cteCurrList as (
		Select 
			wCurrCode, wToCurrCode, 
			wYearMth, 
			max(wFxRate) as wFxRate
		From 
			dbo.mCurrencyPeriod 
		Where 
			wType != 'DATE'
			and wToCurrCode='HKD'
			and wYearMth!='' 
			and wYearMth=@pYearMth					
		Group by 
			wCurrCode, wToCurrCode, wYearMth
	)
	select 	
		@sStoreCashChipBal= sum(wCashChip * cu.wFxRate *(case when e.wTranType='CS' then 1  else -1 end)) 	
	from 
		dbo.eChipTran e with (nolock)
	inner join 
		dbo.mSettlePeriod m on m.wPeriodCodeIn =e.wPeriodCodeIn
	inner join 
		cteCurrList cu on cu.wCurrCode=e.wCurrCode
	where 
		wAgentCodeIn=@pAgentCodeIn
		and e.wType in ('B')
		and m.wYear+m.wMonth <=@pYearMth


	Select 	round(isnull(@sStoreCashChipBal,0),0) as wStoreCashChipBal
			--,
			--isnull(@sHoldChipBal,0) as wHoldChipBal

	return


END
GO
