SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [test].[vwAgentWithCreditInfo] 
AS

SELECT 
	a.RowID, a.wCompNo, a.wCageCodeIn, a.wAgentCode, a.wSubCode, a.wAgentCodeIn, a.wCName, a.wEName, a.wNickName, a.wSex, a.wBirthDate, a.wAddress, a.wTel, a.wTelSMS, a.wTelSMS_Roll, a.wIDType, a.wIDNo, a.wNationality, a.wProvince, a.wLang1, a.wLang2, a.wEmail, a.wRemark, a.wGroupRemark, a.wWebPassword, a.wAgentLevel, a.wUpLvlAgentCodeIn, a.wIntroducerCodeIn, a.wIntroducerCodeIn2, a.wIntroducerRemark, a.wAllLevelAgentCodeIn, a.wMemberCardNo, a.wAuComm, a.wAuStore, a.wAuIOU, a.wAuRoom, a.wAuTicket, a.wAuExp, a.wAuStoreBook, a.wAuOther, a.wAuOtherRemark, a.wRelateAgentCodeIn, a.wAccountType, a.wAccountType1, a.wCreateDate, a.wTerminateDate, a.wLineGrp, a.wStatus, a.wCurAgentCodeIn, a.wCurAgentCode, a.wType, a.wUpdBy, a.wUpdDt, 
    ct.wCreditDay, ct.wCreditAmt, ct.wCapitalAmt, ct.wMthInterestAmt, ct.wPercent,
    ac.wCardNo as wCardNo
FROM
	mAgent a
LEFT JOIN
	eCreditTran ct ON a.wAgentCodeIn = ct.wAgentCodeIn
LEFT JOIN
	mAgentCard ac ON a.wAgentCodeIn = ac.wAgentCodeIn AND ac.wStatus = 'A' AND ac.wType ='30'



GO
