CREATE PROCEDURE [CRMspq].[GetAgentRequestSet]
    (
		/*
			exec  CRMspq.GetAgentRequestSet '1000010180', '1000010191', ''	-- show one of agent
			exec  CRMspq.GetAgentRequestSet '1000010180', '', ''			-- Mix Set with No set
			exec  CRMspq.GetAgentRequestSet '', '', ''						-- Show History that be set
			exec  CRMspq.GetAgentRequestSet '', '1000010191', ''			-- Show History By AgentCodeIn
			
		*/
      @pUpLvlAgentCodeIn VARCHAR(14),  -- 上線
	  @pAgentCodeIn VARCHAR(14),	   -- 指定某個下線戶口	
      @pLineGrp VARCHAR(1)
    )
AS
    BEGIN
    SET NOCOUNT ON;
	declare @sIsHistorySetOnly char(1)
	
	if  (isnull(@pUpLvlAgentCodeIn ,'')='')	
		set @sIsHistorySetOnly ='Y'	
	else
		set @sIsHistorySetOnly ='N'
		
	;with cteAgentLst as (
		Select 
			wAgentCodeIn 
		from 
			dbo.mAgent  with (nolock)
		where 
			(
				(wUpLvlAgentCodeIn= @pUpLvlAgentCodeIn and @sIsHistorySetOnly ='N') or
				(wAgentCodeIn in (Select wAgentCodeIn from dbo.mCRMAgentRequestSet s with (nolock)) and @sIsHistorySetOnly='Y') 
			)
			and (wAgentCodeIn = @pAgentCodeIn or isnull(@pAgentCodeIn,'')='')
			and wStatus='A' 
			and (wLineGrp =@pLineGrp or isnull(@pLineGrp,'')='')								
			and wType='AGENT'
	), cteSetingLst as (
	select 		
		isnull(s.RowID, 0) as RowID,
		a.wAgentCodeIn,
		isnull(s.wIsAppointmentAlert	,'N')	as	wIsAppointmentAlert	,
		isnull(s.wIsJoinEventAlert	,'N')		as	wIsJoinEventAlert	,
		isnull(s.wIsDOBAlert	,'N')			as	wIsDOBAlert	,
		isnull(s.wIsEntertainmentAlert	,'N')	as	wIsEntertainmentAlert	,
		isnull(s.wIsBenefitAlert	,'N')		as	wIsBenefitAlert	,
		isnull(s.wIsPerformanceRpt	,'N')		as	wIsPerformanceRpt	,
		isnull(s.wIsConsumptionRpt	,'N')		as	wIsConsumptionRpt	,
		isnull(s.wIsRepaymentStatus	,'N')		as	wIsRepaymentStatus	,
		isnull(s.wOther	,'N')					as	wOther	,		
		isnull(s.wIsDinnerPartyByAgent	,'N')	as	wIsDinnerPartyByAgent	,
		isnull(s.wIsDinnerPartyByComp	,'N')	as	wIsDinnerPartyByComp	,		
		isnull(s.wIsGiftByAgent	,'N')			as	wIsGiftByAgent	,
		isnull(s.wIsGiftByComp	,'N')			as	wIsGiftByComp	,
		isnull(s.wIsEventInvitation	,'N')		as	wIsEventInvitation	,
		isnull(s.wIs24HrsAssistant	,'N')		as	wIs24HrsAssistant	,
		isnull(s.wIsLimoService	,'N')			as	wIsLimoService	,
		isnull(s.wOtherService	,'')			as	wOtherService	,
		isnull(s.wSpecAgentCodeIn,  '')			as	wSpecAgentCodeIn	,		
		isnull(s.wIsSpecDinnerPartyByAgent	,'N')	as wIsSpecDinnerPartyByAgent	,
		isnull(s.wIsSpecDinnerPartyByComp	,'N')	as wIsSpecDinnerPartyByComp	,		
		isnull(s.wIsSpecGiftByAgent	,'N')			as wIsSpecGiftByAgent	,
		isnull(s.wIsSpecGiftByComp	,'N')			as wIsSpecGiftByComp	,
		isnull(s.wIsSpecEventInvitation	,'N')		as wIsSpecEventInvitation	,
		isnull(s.wIsSpec24HrsAssistant	,'N')		as wIsSpec24HrsAssistant	,
		isnull(s.wIsSpecLimoService	,'N')			as wIsSpecLimoService	,
		isnull(s.wSpecOther	,'')					as wSpecOther	,
		isnull(s.wIsEmail	,'N')					as wIsEmail	,
		isnull(s.wIsSMS,	'N')					as wIsSMS	,
		isnull(s.wIsPhone	,'N')					as wIsPhone	,
		isnull(s.wIsWeChat	,'N')					as wIsWeChat	,
		isnull(s.wOtherContactMethod	,'')		as wOtherContactMethod	,	
		isnull(s.wUpdBy	,-1)						as wUpdBy	,
		isnull(s.wUpdDt	,sysdatetime())				as wUpdDt			
	from 
		cteAgentLst a
	left join 
		dbo.mCRMAgentRequestSet s with (nolock) on a.wAgentCodeIn =s.wAgentCodeIn
	)
	Select
		cast(0 as bit) as wCheckBox
		,s.RowID
		,uplvl.wAgentCode as wUplvlAgentCode
		,uplvl.wAgentCode_Old as wUplvlAgentCode_Old
		,uplvl.wAgentCode_Display as wUplvlAgentCode_Display
		,uplvl.wAgentCodeIn as wUplvlAgentCodeIn
		,uplvl.wCName as wUplvlAgentCName
		,uplvl.wEName as wUplvlAgentEName			
		, m.wAgentCode as wAgentCode
		,m.wAgentCode_Old as wAgentCode_Old
		,m.wAgentCode_Display as wAgentCode_Display
		,m.wAgentCodeIn as wAgentCodeIn
		,m.wCName as wAgentCName
		,m.wEName as wAgentEName			
		,s.wIsAppointmentAlert	
		,s.wIsJoinEventAlert	
		,s.wIsDOBAlert	
		,s.wIsEntertainmentAlert	
		,s.wIsBenefitAlert	
		,s.wIsPerformanceRpt
		,s.wIsConsumptionRpt	
		,s.wIsRepaymentStatus	
		,s.wOther			
		,s.wIsDinnerPartyByAgent	
		,s.wIsDinnerPartyByComp				
		,s.wIsGiftByAgent	
		,s.wIsGiftByComp	
		,s.wIsEventInvitation	
		,s.wIs24HrsAssistant	
		,s.wIsLimoService	
		,s.wOtherService	
		,s.wSpecAgentCodeIn			
		,s.wIsSpecDinnerPartyByAgent
		,s.wIsSpecDinnerPartyByComp		
		,s.wIsSpecGiftByAgent	
		,s.wIsSpecGiftByComp	
		,s.wIsSpecEventInvitation	
		,s.wIsSpec24HrsAssistant	
		,s.wIsSpecLimoService	
		,s.wSpecOther	
		,s.wIsEmail
		,s.wIsSMS
		,s.wIsPhone
		,s.wIsWeChat
		,s.wOtherContactMethod		
		,s.wUpdBy
		,u.wCName as wUpdName
		,s.wUpdDt
	from 
		cteSetingLst s	
	inner join 
		dbo.mAgent m with (nolock) on s.wAgentCodeIn=m.wAgentCodeIn
	inner join 
		dbo.mAgent uplvl with (nolock) on uplvl.wAgentCodeIn=m.wUpLvlAgentCodeIn
	left join 
		dbo.mUsr u with (nolock) on u.RowID=s.wUpdby
	order by 
		s.wUpdDt desc, m.wAgentCodeIn 
		
END