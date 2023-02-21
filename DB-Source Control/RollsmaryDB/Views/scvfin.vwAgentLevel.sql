SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create view [scvfin].[vwAgentLevel] as
select wAgentCodeIn, wAgentLevel, wLvlAgentCodeIn, wEffectYearMth, wExpireYearMth
from mAgentLevel;
GO
