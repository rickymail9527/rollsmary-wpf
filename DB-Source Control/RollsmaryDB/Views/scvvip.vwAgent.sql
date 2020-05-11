SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW
[scvvip].[vwAgent]
AS 
SELECT
RowID, wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCode_Old, wCName, wEName, 
wNickName, wAgentType, wType, wAgentLevel, wAccountType, wAuthIdentity, 
wUpLvlAgentCodeIn, wIntroducerCodeIn, wBirthDate, wSex, wNationality, wProvince, 
wLang1, wLang2, wWrittenLang, wLineGrp, wShareGrp, wSort3,
wCompNo, wIsDirectCreditAcc, wTerminateDate, wIDType, wCity, wCreateDate, 
wUpdDt, wCrtby, wUpdBy, wStatus
FROM
mAgent with (nolock)
GO
