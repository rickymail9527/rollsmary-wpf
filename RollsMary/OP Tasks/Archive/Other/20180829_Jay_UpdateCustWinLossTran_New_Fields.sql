declare @sContext_info AS varbinary(128)
set @sContext_info = cast('skipTableLog' as varbinary(128))
set Context_info @sContext_info

update
	cwt
set
	wAgentCodeIn = rt.wAgentCodeIn,
	wAgentStaffName = ISNULL(rt.wAgentStaffName, '')
from
	Rollsmary.dbo.eCustWinLossTran cwt
left join
	Rollsmary.dbo.eRollTran rt on cwt.wRollTranNo = rt.wTranNo
where
	cwt.wAgentCodeIn = '' and rt.wAgentCodeIn != ''