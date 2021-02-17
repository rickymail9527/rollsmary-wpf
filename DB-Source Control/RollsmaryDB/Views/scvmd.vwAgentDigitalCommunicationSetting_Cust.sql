SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create view [scvmd].[vwAgentDigitalCommunicationSetting_Cust] as
select wAgentCodeIn, 
wAgentCode_Display, 
wAgentCode, 
wCName, 
case when wEmail is null or wEmail = '' then 'N' else 'Y' end as wHasEmail, 
case when wIVRPwd is null or wIVRPwd = '' then 'N' else 'Y' end as wHasIVRPwd, 
case when wQQ is null or wQQ = '' then 'N' else 'Y' end as wHasQQ, 
case when wWeChat is null or wWeChat = '' then 'N' else 'Y' end as wHasWeChat, 
case when wLine is null or wLine = '' then 'N' else 'Y' end as wHasLine,
case when wWhatsapp is null or wWhatsapp = '' then 'N' else 'Y' end as wHasWhatsapp,
wStatus
from mAgent where wType = 'AGENT' and wAgentLevel >= 3 and wStatus in ('A', 'I');






GO
