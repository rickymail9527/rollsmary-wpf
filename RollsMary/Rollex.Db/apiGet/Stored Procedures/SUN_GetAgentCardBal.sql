
CREATE PROCEDURE  [apiGet].[SUN_GetAgentCardBal]
(	
	/*
		API>UO	1.4   Get Agent Card Balance (戶口結餘)		
				-- Global Chip Balance
		
	*/
	
	--  exec apiGet.SUN_GetAgentCardBal '1000010180', '201612'
	

	@pAgentCodeIn	VARCHAR(14),			-- AgentCodeIn		
	@pYearMth	varchar(6)=''

)
AS
BEGIN
	SET NOCOUNT ON
	declare @sStoreCashChipBal numeric(18,4)
	declare @sCompShiftDate datetime
	declare @sMainCompNo int

	if isnull(@pYearMth,'')=''
	begin
		
		Select @sMainCompNo=dbo.fnGetMainCompNo(null, '')
		Select  Top 1	
			@sCompShiftDate= wDate 
		from 
			dbo.eCompShift with (nolock) 
		where 
			wCompNo=@sMainCompNo 
		order by 
			wDate desc
		
		-- Get Related Year + Month
		Select 
			@pYearMth=wYear+wMonth 
		from 
			dbo.mSettlePeriod with (nolock)
		where 
			wCompNo =@sMainCompNo
			and @sCompShiftDate between wStartDate and wEndDate
	end
	--select @pYearMth
	--declare @sHoldChipBal numeric(18,4)
	
	DECLARE @sRtnList AS TABLE
	(
		wAmount numeric(18,4) not null default(0),
		wCurrCode VARCHAR(3)
	)
	--dbml
	
	--Select * from @sRtnList 
	--return 
	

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
	
	--;with cteCurrList as (
	--	Select 
	--		wCurr, wFxRate 
	--	from 
	--		dbo.fnGetCurrList('', 'HKD', @pYearMth, '', '')
	--)
	select 	
		sum(wCashChip *(case when e.wTranType='CS' then 1  else -1 end)) as wAmount,
		wCurrCode
	from 
		dbo.eChipTran e with (nolock)
	inner join 
		dbo.mSettlePeriod m on m.wPeriodCodeIn =e.wPeriodCodeIn
	--inner join 
	--	cteCurrList cu on cu.wCurr=e.wCurrCode
	where 
		wAgentCodeIn=@pAgentCodeIn
		and e.wType in ('B')
		and e.wIsInternal ='N'
		and m.wYear+m.wMonth <=@pYearMth
	Group by wCurrCode

	--Select 	round(isnull(@sStoreCashChipBal,0),0) as wStoreCashChipBal
			--,
			--isnull(@sHoldChipBal,0) as wHoldChipBal



	return


END