-- 戶口列表> 修改戶口記錄 >> Is enable for 頂部 Button "會籍部"
if not exists (Select * from mSysTable where wItemCode ='IS_ENABLE_CRM_AGENT_CONTACT_METHOD')
begin
	insert into  mSysTable (wItemCode,	wDesc,	wValue,	wType,	wCompNo,	wIsEditByUser,	wLocationGrp)
	 select 'IS_ENABLE_CRM_AGENT_CONTACT_METHOD', 'Is Enable CRM Agent Contact Method?',	'N', 'SYS',	0,	0,''
end

/*
update m set wValue='Y'
--Select * 
from mSysTable m where wItemCode ='IS_ENABLE_CRM_AGENT_CONTACT_METHOD'
*/