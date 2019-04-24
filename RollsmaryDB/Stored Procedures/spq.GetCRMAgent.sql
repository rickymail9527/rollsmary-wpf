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
   			SELECT RowID, wCompNo, wAgentCode, wAgentCode_Old, wAgentCodeIn, wCName, wNickName, wSex, wBirthDate, wAddress, wTel, wTelSMS, wTelSMS_Roll, wTelSMS_IOU, wTelSMS_Exp, wIDType
				,wIDNo, wNationality, wProvince, wLang1, wEmail, wRemark, wGroupRemark, wAgentLevel, wIntroducerCodeIn, wIntroducerCodeIn2, wIntroducerRemark, wAuComm, wAuStore, wAuIOU
				,wAuRoom, wAuTicket, wAuExp, wAuStoreBook, wAuOther, wAuOtherRemark, wAccountType, wAccountType1, wCreateDate, wTerminateDate, wStatus, wCurAgentCodeIn, wCurAgentCode
				,wType, wUpdDt, wUpLvlAgentCodeIn, wAuthIdentity, wIsDirectCreditAcc, wShareJoinDate, wCapitalAmt, wUpLvlAgentCode, wAuthType, wCardNo, wIsNewCard, wAgentCreateAmt
				,wIsIncludeDLAgent, wAgentType, wLevelType, wIsHighDeposit, wIsMIShare, wIsShareLv1, wIsShareLv2 
			FROM dbo.CRM_vwAgent 
			WHERE wStatus = 'A' AND wType = 'AUTH'
			ORDER BY wType, wAgentLevel;
		ELSE
			SELECT RowID, wCompNo, wAgentCode, wAgentCode_Old, wAgentCodeIn, wCName, wNickName, wSex, wBirthDate, wAddress, wTel, wTelSMS, wTelSMS_Roll, wTelSMS_IOU, wTelSMS_Exp, wIDType
				,wIDNo, wNationality, wProvince, wLang1, wEmail, wRemark, wGroupRemark, wAgentLevel, wIntroducerCodeIn, wIntroducerCodeIn2, wIntroducerRemark, wAuComm, wAuStore, wAuIOU
				,wAuRoom, wAuTicket, wAuExp, wAuStoreBook, wAuOther, wAuOtherRemark, wAccountType, wAccountType1, wCreateDate, wTerminateDate, wStatus, wCurAgentCodeIn, wCurAgentCode
				,wType, wUpdDt, wUpLvlAgentCodeIn, wAuthIdentity, wIsDirectCreditAcc, wShareJoinDate, wCapitalAmt, wUpLvlAgentCode, wAuthType, wCardNo, wIsNewCard, wAgentCreateAmt
				,wIsIncludeDLAgent, wAgentType, wLevelType, wIsHighDeposit, wIsMIShare, wIsShareLv1, wIsShareLv2 
			FROM dbo.CRM_vwAgent 
			WHERE wStatus = 'A' AND wUpLvlAgentCode = @pAgentCode AND wType = 'AUTH'
			ORDER BY wAuthType;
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
