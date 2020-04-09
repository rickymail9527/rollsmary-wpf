SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO







CREATE VIEW [dbo].[CRM_vwAgent]
AS

SELECT 
	DISTINCT
	a.RowID, a.wCompNo, a.wAgentCode, a.wAgentCode_Old, a.wAgentCodeIn, a.wCName, a.wNickName, a.wSex, a.wBirthDate, a.wAddress, a.wTel, a.wTelSMS, a.wTelSMS_Roll, a.wTelSMS_IOU, a.wTelSMS_Exp, 
    a.wIDType, a.wIDNo, a.wNationality, a.wProvince, a.wLang1, a.wEmail, a.wRemark, a.wGroupRemark, a.wAgentLevel, a.wIntroducerCodeIn, 
    a.wIntroducerCodeIn2, a.wIntroducerRemark, 
    a.wAuComm, a.wAuStore, a.wAuIOU, a.wAuRoom, a.wAuTicket, a.wAuExp, a.wAuStoreBook, a.wAuOther, a.wAuOtherRemark, 
    a.wAccountType, a.wAccountType1, a.wCreateDate, a.wTerminateDate, a.wStatus, a.wCurAgentCodeIn, a.wCurAgentCode, a.wType, a.wUpdDt,
    a.wUpLvlAgentCodeIn, a.wAuthIdentity, a.wIsDirectCreditAcc, a.wShareJoinDate,
    ISNULL(ct.wCapitalAmt, 0) AS wCapitalAmt,
    aUP.wAgentCode AS wUpLvlAgentCode,
	ml.wTitle AS wAuthType,
	 mac.wCardNo AS wCardNo,
	CASE WHEN 
		(wCardNo LIKE '1680268800______' AND wCardNo > '1680268800150000') OR 
        (wCardNo LIKE '1680268803______' AND wCardNo > '1680268803020000')
    THEN 1 ELSE 0 END AS wIsNewCard,
	a.wAgentCreateAmt,
	CASE WHEN mal.wCountDL > 1 
	THEN 'Y' ELSE 'N' END AS wIsIncludeDLAgent,
	a.wAgentType,
	a.wLevelType,
	wIsHighDeposit = CASE WHEN ISNULL(ab.wMthInterestAmt, 0) + ISNULL(ab.wStoreCashChip, 0) >= 10000000 THEN 'Y' ELSE 'N' END,
	wIsMIShare = CASE WHEN ISNULL(ab.wMthInterestAmt, 0) > 0 THEN 'Y' ELSE 'N' END,
	wIsShareLv1 = CASE WHEN mas.wIsShareGrp = '' AND mas.wShareLevel = 1 AND mas.wGroupHasCapital = 1 THEN 'Y' ELSE 'N' END,
	wIsShareLv2 = CASE WHEN mas.wIsShareGrp = '' AND mas.wShareLevel = 2 AND mas.wGroupHasCapital = 1 THEN 'Y' ELSE 'N' END
FROM 
	mAgent a
--LEFT JOIN
--	cteAgentRemarkHis arh ON a.wAgentCodeIn = arh.wAgentCodeIn
LEFT JOIN
		(SELECT 
			wAgentCodeIn,
    		SUM(ab.wStoreCashChip) AS wStoreCashChip, 
            SUM(ab.wMthInterestAmt) AS wMthInterestAmt
		FROM
    		mAgentBal ab WITH (NOLOCK)
		WHERE ab.wCurrCode = 'HKD'
		GROUP BY
			wAgentCodeIn
		) AS ab ON a.wAgentCodeIn = ab.wAgentCodeIn
LEFT JOIN (
		SELECT ect.wAgentCodeIn,
			SUM(ISNULL(ect.wCapitalAmt, 0)) + SUM(ISNULL(ect.wForeignCapitalAmt, 0) * ISNULL(ect.wFxRate, 1)) AS wCapitalAmt
		FROM dbo.eCreditTran ect
		WHERE ect.wStatus = 'O'
		GROUP BY ect.wAgentCodeIn
		) ct ON a.wAgentCodeIn = ct.wAgentCodeIn
LEFT JOIN
	mAgent aUp ON a.wUpLvlAgentCodeIn = aup.wAgentCodeIn
LEFT JOIN
	mLookUp AS ml ON a.wAuthIdentity = ml.wCode AND ml.wType = 'ACCT_AUTHTYPE' AND ml.wActive ='Y'	
LEFT JOIN
	(SELECT MAX(wCardNo) AS wCardNo,wAgentCodeIn FROM mAgentCard WHERE wType='3' GROUP BY wAgentCodeIn ) AS mac ON a.wAgentCodeIn=mac.wAgentCodeIn 
LEFT JOIN 
	mPreferenceForm mp ON mp.wRecordRid =a.wAgentCodeIn
LEFT JOIN 
	(SELECT wLvlAgentCodeIn,COUNT(*) AS wCountDL FROM mAgentLevel WHERE wExpireYearMth = '' GROUP BY wLvlAgentCodeIn) AS  mal ON a.wAgentCodeIn = mal.wLvlAgentCodeIn
LEFT JOIN
	(SELECT wAgentCodeIn, wShareLevel, wIsShareGrp, wGroupHasCapital FROM mAgentLevel WHERE wExpireYearMth = '' AND wAgentCodeIn = wLvlAgentCodeIn) AS mas ON a.wAgentCodeIn = mas.wAgentCodeIn
WHERE 
	(a.wType IN ('Agent','Auth','STORE') OR a.wAgentCode IN (N'營運卡',N'營運'))










GO
GRANT DELETE ON  [dbo].[CRM_vwAgent] TO [supportLimo]
GO
GRANT INSERT ON  [dbo].[CRM_vwAgent] TO [supportLimo]
GO
GRANT SELECT ON  [dbo].[CRM_vwAgent] TO [supportLimo]
GO
GRANT UPDATE ON  [dbo].[CRM_vwAgent] TO [supportLimo]
GO
GRANT VIEW DEFINITION ON  [dbo].[CRM_vwAgent] TO [supportLimo]
GO
