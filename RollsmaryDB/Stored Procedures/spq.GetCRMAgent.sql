SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCRMAgent]
(
	@pShowAuthorize		varchar(1) = 'N',
	@pAgentCode			NVARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON;
    IF @pShowAuthorize = 'Y'
	BEGIN
		IF @pAgentCode = 'ALL'
		BEGIN
			;WITH cteAuthAccess AS (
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
   			SELECT RowID, wCompNo, wAgentCode, wAgentCode_Old, cva.wAgentCodeIn, wCName, wNickName, wSex, wBirthDate, wAddress, wTel, wTelSMS, wTelSMS_Roll, wTelSMS_IOU, wTelSMS_Exp, wIDType
				,wIDNo, wNationality, wProvince, wLang1, wEmail, wRemark, wGroupRemark, wAgentLevel, wIntroducerCodeIn, wIntroducerCodeIn2, wIntroducerRemark, ISNULL(caa.wAuComm, 'N') AS wAuComm
				, ISNULL(caa.wAuStore, 'N') AS wAuStore, ISNULL(caa.wAuIOU, 'N') AS wAuIOU ,ISNULL(caa.wAuRoom, 'N') AS wAuRoom
				, wAuTicket, wAuExp, wAuStoreBook, wAuOther, wAuOtherRemark, wAccountType, wAccountType1, wCreateDate, wTerminateDate, wStatus, wCurAgentCodeIn, wCurAgentCode
				,wType, wUpdDt, wUpLvlAgentCodeIn, wAuthIdentity, wIsDirectCreditAcc, wShareJoinDate, wCapitalAmt, wUpLvlAgentCode, wAuthType, wCardNo, wIsNewCard, wAgentCreateAmt
				,wIsIncludeDLAgent, wAgentType, wLevelType, wIsHighDeposit, wIsMIShare, wIsShareLv1, wIsShareLv2 
			FROM dbo.CRM_vwAgent cva
			LEFT JOIN cteAuthAccess caa
				ON caa.wAgentCodeIn = cva.wAgentCodeIn
			WHERE wStatus = 'A' AND wType = 'AUTH'
			ORDER BY wType, wAgentLevel;
		END
		ELSE
		BEGIN
			;WITH cteAuthAccess AS (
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
			SELECT RowID, wCompNo, wAgentCode, wAgentCode_Old, cva.wAgentCodeIn, wCName, wNickName, wSex, wBirthDate, wAddress, wTel, wTelSMS, wTelSMS_Roll, wTelSMS_IOU, wTelSMS_Exp, wIDType
				,wIDNo, wNationality, wProvince, wLang1, wEmail, wRemark, wGroupRemark, wAgentLevel, wIntroducerCodeIn, wIntroducerCodeIn2, wIntroducerRemark, ISNULL(caa.wAuComm, 'N') AS wAuComm
				, ISNULL(caa.wAuStore, 'N') AS wAuStore, ISNULL(caa.wAuIOU, 'N') AS wAuIOU ,ISNULL(caa.wAuRoom, 'N') AS wAuRoom
				, wAuTicket, wAuExp, wAuStoreBook, wAuOther, wAuOtherRemark, wAccountType, wAccountType1, wCreateDate, wTerminateDate, wStatus, wCurAgentCodeIn, wCurAgentCode
				,wType, wUpdDt, wUpLvlAgentCodeIn, wAuthIdentity, wIsDirectCreditAcc, wShareJoinDate, wCapitalAmt, wUpLvlAgentCode, wAuthType, wCardNo, wIsNewCard, wAgentCreateAmt
				,wIsIncludeDLAgent, wAgentType, wLevelType, wIsHighDeposit, wIsMIShare, wIsShareLv1, wIsShareLv2 
			FROM dbo.CRM_vwAgent cva
			LEFT JOIN cteAuthAccess caa
				ON caa.wAgentCodeIn = cva.wAgentCodeIn
			WHERE wStatus = 'A' AND wUpLvlAgentCode = @pAgentCode AND wType = 'AUTH'
			ORDER BY wAuthType;
		END
	END
	ELSE IF @pShowAuthorize = 'N'
	BEGIN
		IF @pAgentCode = 'ALL'
   			SELECT RowID, wCompNo, wAgentCode, wAgentCode_Old, wAgentCodeIn, wCName, wNickName, wSex, wBirthDate, wAddress, wTel, wTelSMS, wTelSMS_Roll, wTelSMS_IOU, wTelSMS_Exp, wIDType
				,wIDNo, wNationality, wProvince, wLang1, wEmail, wRemark, wGroupRemark, wAgentLevel, wIntroducerCodeIn, wIntroducerCodeIn2, wIntroducerRemark, wAuComm, wAuStore, wAuIOU
				,wAuRoom, wAuTicket, wAuExp, wAuStoreBook, wAuOther, wAuOtherRemark, wAccountType, wAccountType1, wCreateDate, wTerminateDate, wStatus, wCurAgentCodeIn, wCurAgentCode
				,wType, wUpdDt, wUpLvlAgentCodeIn, wAuthIdentity, wIsDirectCreditAcc, wShareJoinDate, wCapitalAmt, wUpLvlAgentCode, wAuthType, wCardNo, wIsNewCard, wAgentCreateAmt
				,wIsIncludeDLAgent, wAgentType, wLevelType, wIsHighDeposit, wIsMIShare, wIsShareLv1, wIsShareLv2 
			FROM dbo.CRM_vwAgent 
			WHERE wStatus = 'A' AND wType <> 'AUTH' 
			ORDER BY wType, wAgentLevel;
		ELSE
			SELECT RowID, wCompNo, wAgentCode, wAgentCode_Old, wAgentCodeIn, wCName, wNickName, wSex, wBirthDate, wAddress, wTel, wTelSMS, wTelSMS_Roll, wTelSMS_IOU, wTelSMS_Exp, wIDType
				,wIDNo, wNationality, wProvince, wLang1, wEmail, wRemark, wGroupRemark, wAgentLevel, wIntroducerCodeIn, wIntroducerCodeIn2, wIntroducerRemark, wAuComm, wAuStore, wAuIOU
				,wAuRoom, wAuTicket, wAuExp, wAuStoreBook, wAuOther, wAuOtherRemark, wAccountType, wAccountType1, wCreateDate, wTerminateDate, wStatus, wCurAgentCodeIn, wCurAgentCode
				,wType, wUpdDt, wUpLvlAgentCodeIn, wAuthIdentity, wIsDirectCreditAcc, wShareJoinDate, wCapitalAmt, wUpLvlAgentCode, wAuthType, wCardNo, wIsNewCard, wAgentCreateAmt
				,wIsIncludeDLAgent, wAgentType, wLevelType, wIsHighDeposit, wIsMIShare, wIsShareLv1, wIsShareLv2 
			FROM dbo.CRM_vwAgent 
			WHERE wStatus = 'A' AND wAgentCode = @pAgentCode AND wType <> 'AUTH';
	END
END
GO
