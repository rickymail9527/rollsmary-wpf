SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create view [scvit].[vwLookUp] as
select wType, wCode, wSeqNo, wTitle, wStatus 
from mLookUp where wType in ('CONTACT_CATEGORY', 'CONTACT_PERIOD', 'CONTACT_PURPOSE', 'CONTACT_SUB_CATEGORY') 
and wLangCd = 'zh-tw';
GO
