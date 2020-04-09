SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[UO_GetSMSNotifySetting]
(	
	/*
		Get Agent SMS Notification Setting
	*/
	
	-- exec apiGet.UO_GetSMSNotifySetting '1000010180'
	
	@pAgentCodeIn	VARCHAR(14)			-- AgentCodeIn		

)
AS
BEGIN
	SET NOCOUNT ON
	-- dbml
	/*
	Select 
		cast('' as varchar(50)) as wGrpID,
		cast('' as varchar(10)) as wType,
		cast('' as varchar(5)) as wStatus	
		
	return 
	*/		
	create table #sBaseSet(
		wGrpID varchar(50)
	)	
	create table #sTypeSet (
		wType varchar(10)
	)	
	create table #sRtnLst (
		wGrpID varchar(50),
		wType varchar(10),
		wStatus varchar(5)
	)
	if not Exists (Select RowID from mAgent with (nolock) where wAgentCodeIn =@pAgentCodeIn)
	begin
		goto ErrorHandle		
	end
	insert into #sBaseSet 
		Select 'SMS_GRP_ACCOUNT'
		union all
		Select 'SMS_GRP_IOU'
		union all
		Select 'SMS_GRP_ROLLING'
		union all
		Select 'SMS_GRP_COMMISSION'
		union all
		Select 'SMS_GRP_STORE'
		union all
		Select 'SMS_GRP_EXPENSE'
		union all
		Select 'SMS_GRP_TELEBET'
		union all
		Select 'SMS_GRP_PROMO'
		union all
		Select 'SMS_GRP_OTHER'

	insert into #sTypeSet 
		Select 'APP_UO'
		union all
		Select 'SMS_UO'

	insert into #sRtnLst (wGrpID , wType, wStatus )
	Select	b.wGrpID as wGrpID , 
			t.wType, 
			'T' as wSatus 
	from #sBaseSet b cross join #sTypeSet t

	update c 
		set c.wStatus =gs.wStatus 
	from #sRtnLst c
	left join eUsrSMSGroupSet gs on 
					gs.wSMSGrp=c.wGrpID 
					and gs.wOutputType =c.wType 
					and gs.wAgentCodeIn =@pAgentCodeIn 
	where gs.wAgentCodeIn =@pAgentCodeIn 

  
    update s set wGrpID=replace(wGrpID, 'SMS_GRP_', ''),
			  wType=replace(wType, '_UO', ''),
			  wStatus=(case when wStatus='A' then 'ON' else 'OFF' end)
	from #sRtnLst s

	--Return
ErrorHandle:
	Select * from #sRtnLst order by wGrpID , wStatus 

	IF OBJECT_ID('tempdb..#sBaseSet') IS NOT NULL 
		DROP TABLE #sBaseSet
	IF OBJECT_ID('tempdb..#sTypeSet') IS NOT NULL 
		DROP TABLE #sTypeSet
	IF OBJECT_ID('tempdb..#sRtnLst') IS NOT NULL 
		DROP TABLE #sRtnLst
	return
END
GO
GRANT EXECUTE ON  [apiGet].[UO_GetSMSNotifySetting] TO [ITUserSU]
GO
