SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create view [scvit].[vwAgentLevel] as
select wAgentCodeIn, wAgentLevel, wLvlAgentCodeIn, wEffectYearMth, wExpireYearMth
from mAgentLevel;
GO
