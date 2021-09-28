SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW
[scvmd].[vwAgentLevel]
AS
SELECT
wAgentCodeIn, wAgentLevel, wLvlAgentCodeIn, wEffectYearMth, wExpireYearMth
FROM
mAgentLevel with (nolock)
GO
