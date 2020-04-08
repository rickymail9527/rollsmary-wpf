SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




CREATE VIEW [testvipRpt].[vwAgentLevel_VIP] AS 

SELECT 
wAgentCodeIn, 
wAgentLevel, 
wLvlAgentCodeIn , 
wEffectYearMth,
wExpireYearMth 
FROM dbo.mAgentLevel





GO
