SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW
[scvvip].[vwAgentLevel]
AS
SELECT
wAgentCodeIn, wAgentLevel, wLvlAgentCodeIn, wEffectYearMth, wExpireYearMth
FROM
mAgentLevel with (nolock)
GO
