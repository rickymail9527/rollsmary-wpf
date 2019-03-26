SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [dbo].[vwVIPAndShareholder]
AS
SELECT
	a.RowID, a.wCompNo, a.wCageCodeIn, a.wAgentCode, a.wSubCode, a.wAgentCodeIn, a.wCName, a.wEName, 
    a.wNickName, a.wSex, a.wBirthDate, a.wAddress, a.wTel, a.wTelSMS, a.wTelSMS_Roll, a.wIDType, a.wIDNo, 
    a.wNationality, a.wProvince, a.wLang1, a.wLang2, a.wEmail, a.wRemark, a.wGroupRemark, a.wWebPassword, 
    a.wAgentLevel, a.wUpLvlAgentCodeIn, a.wIntroducerCodeIn, a.wIntroducerCodeIn2, a.wIntroducerRemark, 
    a.wAllLevelAgentCodeIn, a.wMemberCardNo, a.wAuComm, a.wAuStore, a.wAuIOU, a.wAuRoom, a.wAuTicket, a.wAuExp, 
    a.wAuStoreBook, a.wAuOther, a.wAuOtherRemark, a.wRelateAgentCodeIn, wAccountType = lu.wTitle, a.wAccountType1, 
    a.wCreateDate, a.wTerminateDate, a.wLineGrp, a.wStatus, a.wCurAgentCodeIn, a.wCurAgentCode, a.wType, a.wUpdBy, a.wUpdDt,
    CASE WHEN ISNULL(ct.wCapitalAmt,0) > 0 THEN 'Shareholder' ELSE '' END AS wShareholder
FROM
	mAgent a
LEFT JOIN
	eCreditTran ct ON a.wAgentCodeIn = ct.wAgentCodeIn AND ct.wStatus = 'O'
LEFT JOIN
	mLookup lu ON a.wAccountType = lu.wCode AND lu.wType = 'AGENT_ACCT_TYPE' AND lu.wActive = 'Y'
WHERE
	a.wType = 'AGENT'
AND
	a.wStatus = 'A'
AND
	(a.wAccountType IN ('VIP','VVIP', '3', '4', '5', '6', '7') OR ISNULL(ct.wCapitalAmt,0) > 0)




GO
