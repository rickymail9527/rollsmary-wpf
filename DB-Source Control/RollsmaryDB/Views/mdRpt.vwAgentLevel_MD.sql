SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE VIEW [mdRpt].[vwAgentLevel_MD] AS 

SELECT 
mal.wAgentCodeIn, 
mal.wAgentLevel, 
mal.wLvlAgentCodeIn , 
mal.wEffectYearMth,
mal.wExpireYearMth 
FROM dbo.mAgentLevel mal
INNER JOIN dbo.mAgent ma
	ON ma.wAgentCodeIn = mal.wAgentCodeIn
WHERE ma.wLineGrp <> 'V'




GO
