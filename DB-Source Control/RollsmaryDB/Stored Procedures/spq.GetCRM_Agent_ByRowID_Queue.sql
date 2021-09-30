SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--DROP PROCEDURE [dbo].[GetCRM_Agent_ByRowID]

CREATE PROCEDURE [spq].[GetCRM_Agent_ByRowID_Queue]
	@pRowId	BIGINT
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
	BEGIN TRANSACTION;

	;WITH cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wCapitalAmt, wForeignCapitalAmt, wFxRate, wStatus FROM dbo.eCreditTran AS ect WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wCapitalAmt, wForeignCapitalAmt, wFxRate, wStatus FROM arch.vwCreditTran AS vct WITH (nolock)
	),
	cteAuthAccess AS (
		SELECT maaa.wAgentCodeIn,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_COMM') THEN maaa.wValue END), 'N') AS wAuComm,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_IOU') THEN maaa.wValue END), 'N') AS wAuIOU,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_ROOM') THEN maaa.wValue END), 'N') AS wAuRoom,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_STORE') THEN maaa.wValue END), 'N') AS wAuStore,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_SHOPPING') THEN maaa.wValue END), 'N') AS wAuShopping
		FROM dbo.mLookUp mlu
		LEFT JOIN dbo.mAgentAuthAccess maaa
			ON maaa.wAuTypeCode = mlu.wCode
		WHERE mlu.wType = 'AG_AUTH_ACCESS'
			AND mlu.wCode IN ('AU_COMM', 'AU_IOU', 'AU_ROOM', 'AU_STORE', 'AU_SHOPPING')
		GROUP BY maaa.wAgentCodeIn
	)
	SELECT 
		DISTINCT
		a.RowID, a.wCompNo, a.wAgentCode, a.wAgentCode_Old, a.wAgentCodeIn, a.wCName, a.wNickName, a.wSex, a.wBirthDate, a.wAddress, a.wTel, a.wTelSMS, a.wTelSMS_Roll, a.wTelSMS_IOU, a.wTelSMS_Exp, 
		a.wIDType, a.wIDNo, a.wNationality, a.wProvince, a.wLang1, a.wEmail, a.wRemark, a.wGroupRemark, a.wAgentLevel, a.wIntroducerCodeIn, 
		a.wIntroducerCodeIn2, a.wIntroducerRemark, 
		ISNULL(caa.wAuComm, 'N') AS wAuComm, ISNULL(caa.wAuStore, 'N') AS wAuStore, ISNULL(caa.wAuIOU, 'N') AS wAuIOU ,ISNULL(caa.wAuRoom, 'N') AS wAuRoom, 
		a.wAuTicket, a.wAuExp, a.wAuStoreBook, a.wAuOther, a.wAuOtherRemark, 
		a.wAccountType, a.wAccountType1, a.wCreateDate, a.wTerminateDate, a.wStatus, a.wCurAgentCodeIn, a.wCurAgentCode, a.wType, a.wUpdDt,
		a.wUpLvlAgentCodeIn, a.wAuthIdentity, a.wIsDirectCreditAcc, a.wShareJoinDate,
		isnull(ct.wCapitalAmt, 0) AS wCapitalAmt,
		aUP.wAgentCode AS wUpLvlAgentCode,
		ml.wTitle as wAuthType,
		 mac.wCardNo as wCardNo,
		CASE WHEN 
			(wCardNo LIKE '1680268800______' AND wCardNo > '1680268800150000') OR 
			(wCardNo LIKE '1680268803______' AND wCardNo > '1680268803020000')
		THEN 1 ELSE 0 END as wIsNewCard,
		a.wAgentCreateAmt,
		CASE WHEN mal.wCountDL > 1 
		THEN 'Y' ELSE 'N' END as wIsIncludeDLAgent,
		a.wAgentType,
		a.wLevelType,
		wIsHighDeposit = CASE WHEN ISNULL(ab.wMthInterestAmt, 0) + ISNULL(ab.wStoreCashChip, 0) >= 10000000 THEN 'Y' ELSE 'N' END,
		wIsMIShare = CASE WHEN ISNULL(ab.wMthInterestAmt, 0) > 0 THEN 'Y' ELSE 'N' END,
		wIsShareLv1 = CASE WHEN mas.wIsShareGrp = '' AND mas.wShareLevel = 1 AND mas.wGroupHasCapital = 1 THEN 'Y' ELSE 'N' END,
		wIsShareLv2 = CASE WHEN mas.wIsShareGrp = '' AND mas.wShareLevel = 2 AND mas.wGroupHasCapital = 1 THEN 'Y' ELSE 'N' END
	FROM 
		mAgent a
	LEFT JOIN cteAuthAccess caa
		ON caa.wAgentCodeIn = a.wAgentCodeIn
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
			) as ab ON a.wAgentCodeIn = ab.wAgentCodeIn
	LEFT JOIN (
			SELECT ect.wAgentCodeIn,
				SUM(isnull(ect.wCapitalAmt, 0)) + SUM(isnull(ect.wForeignCapitalAmt, 0) * isnull(ect.wFxRate, 1)) AS wCapitalAmt
			FROM cteAllCreditTran ect
			WHERE ect.wStatus = 'O'
			GROUP BY ect.wAgentCodeIn
			) ct ON a.wAgentCodeIn = ct.wAgentCodeIn
	LEFT JOIN
		mAgent aUp ON a.wUpLvlAgentCodeIn = aup.wAgentCodeIn
	LEFT JOIN
		mLookUp as ml on a.wAuthIdentity = ml.wCode and ml.wType = 'ACCT_AUTHTYPE' and ml.wActive ='Y'	
	LEFT JOIN
		(SELECT MAX(wCardNo) as wCardNo,wAgentCodeIn From mAgentCard WHERE wType='3' GROUP BY wAgentCodeIn ) as mac on a.wAgentCodeIn=mac.wAgentCodeIn 
	LEFT JOIN 
		mPreferenceForm mp on mp.wRecordRid =a.wAgentCodeIn
	LEFT JOIN 
		(SELECT wLvlAgentCodeIn,COUNT(*) as wCountDL FROM mAgentLevel WHERE wExpireYearMth = '' GROUP BY wLvlAgentCodeIn) as  mal on a.wAgentCodeIn = mal.wLvlAgentCodeIn
	LEFT JOIN
		(SELECT wAgentCodeIn, wShareLevel, wIsShareGrp, wGroupHasCapital FROM mAgentLevel WHERE wExpireYearMth = '' and wAgentCodeIn = wLvlAgentCodeIn) as mas ON a.wAgentCodeIn = mas.wAgentCodeIn
	WHERE 
		(a.wType IN ('Agent','Auth','STORE') OR a.wAgentCode IN (N'營運卡',N'營運')) AND a.RowID = @pRowId

	COMMIT
END
GO
