SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [vipRpt].[vwAgentAuthProfile_VIP] AS 

SELECT rowId, wAgentCodeIn, wUpLvlAgentCodeIn, wCName, wEName, wNickName, wSex, 
wBirthDate, wIDType, wIDNo, wNationality, wLang1, wStatus,
wType, wAuthIdentity, wUpdDt 
FROM rollsmary.dbo.mAgent 
WHERE wType <> 'AGENT';

GO
