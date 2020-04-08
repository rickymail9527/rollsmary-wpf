SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentByLineGrp]
	@pLineGrp VARCHAR(15),
	@pUserRid BIGINT,
	@pFromIPadUserRid BIGINT
AS
BEGIN
	IF ISNULL(@pLineGrp,'') = ''
	BEGIN
		SET @pLineGrp = '*';
		IF @pUserRid IS NOT NULL
		BEGIN
			SELECT @pLineGrp = wLineGrp FROM mUsr WHERE RowID = @pUserRid AND wStatus = 'ACTIVE';
		END
		IF @pFromIPadUserRid IS NOT NULL
		BEGIN
			SELECT @pLineGrp = wLineGrp FROM mUsr WHERE RowID = @pFromIPadUserRid AND wStatus = 'ACTIVE';
		END
	END
	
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
	SELECT        a.RowID, a.wCompNo, a.wCageCodeIn, a.wGroupNo, a.wAgentNo, a.wAgentCode_Old, a.wAgentCode_Src, 
                         '|' + a.wAgentCode_Src + '|' + a.wAgentCode_Old + '|' AS wAgentCode_SrcStr, a.wAgentCode_Display, a.wAgentCode, a.wSubCode, a.wAgentCodeIn, a.wCName, 
                         a.wEName, a.wNickName, a.wSex, a.wBirthDate, a.wAddress, a.wTel, a.wTelSMS, a.wTelSMS_Roll, a.wTelSMS_IOU, a.wIDType, a.wIDNo, a.wNationality, 
                         a.wProvince, a.wLang1, a.wLang2, a.wEmail, a.wRemark, a.wGroupRemark, a.wWebPassword, a.wAgentLevel, a.wUpLvlAgentCodeIn, a.wIntroducerCodeIn, 
                         a.wIntroducerCodeIn2, a.wIntroducerRemark, a.wAllLevelAgentCodeIn, a.wMemberCardNo, ISNULL(caa.wAuComm, 'N') AS wAuComm,
						ISNULL(caa.wAuStore, 'N') AS wAuStore,
						ISNULL(caa.wAuIOU, 'N') AS wAuIOU,
						ISNULL(caa.wAuRoom, 'N') AS wAuRoom, a.wAuTicket, a.wAuExp, 
                         a.wAuStoreBook, a.wAuOther, a.wAuOtherRemark, a.wRelateAgentCodeIn, a.wAccountType, a.wAccountType1, a.wCreateDate, a.wTerminateDate, a.wStatus, 
                         a.wCurAgentCodeIn, a.wCurAgentCode, a.wType, a.wLineGrp, a.wUpdBy, a.wUpdDt, a.wStoreLock, a.wStoreNegative, a.wSort1, a.wSort2, a.wSort3, a.wShareJoinDate, 
                         a.wIsShareGrp, a.wShareLevel, a.wTelSMS_Exp, a.wSmsSingleRoom, a.wTelOther, a.wIntroducerStaff, a.wCity, a.wAuthIdentity, a.wShareGrp, a.wCanBeElite, 
                         a.wIsInterestedInGoft, a.wIsBindingMobileSunApps, a.wIsNameCardProvided, a.wOverseasVIPExp, a.wOverseasVIPExpDtl, a.wSpokenLang, a.wSpokenOther, 
                         a.wWrittenLang, a.wContactMethod, a.wAgentType, a.wLevelType, a.wHoldStoreCashChip, a.wIVRPwd, a.wIsDirectCreditAcc, 
                         (CASE WHEN ISNULL(a.wAgentLevel - ISNULL(v.wAgentLevel, 2) + 2, 7) > 3 THEN 7 ELSE ISNULL(a.wAgentLevel - ISNULL(v.wAgentLevel, 2) + 2, 7) END) 
                         AS wSearchAgentLevel, ca.wCName AS wCageCName, co.wCName AS wCompCName, u.wCName AS wUpdByCName, u.wUsrId AS wUpdByUsrID, 
                         ca.wEName AS wCageEName, co.wEName AS wCompEName, uu.wCName AS wAuthByCName, uu.wUsrId AS wAuthByUsrId, mg.wCName AS wIntroducerCName, 
                         a.wIOUContractNo, a.wCashIOUContractNo, a.wAgentCreateAmt, a.wImportRid, a.wViewGrp, a.wExpireDatetime
	FROM dbo.mAgent AS a
	LEFT OUTER JOIN (
		SELECT DISTINCT wAgentCodeIn,
			wAgentLevel,
			wShareLevel
		FROM dbo.mAgentLevel
		WHERE (wIsShareGrp = 'Y')
			AND (wExpireYearMth = '')
		) AS v
		ON v.wAgentCodeIn = a.wAgentCodeIn
			AND v.wShareLevel = a.wShareLevel
	LEFT JOIN cteAuthAccess caa
		ON caa.wAgentCodeIn = a.wAgentCodeIn
	LEFT OUTER JOIN dbo.mCage AS ca WITH (NOLOCK)
		ON a.wCageCodeIn = ca.wCageCodeIn
	LEFT OUTER JOIN dbo.mCompany AS co WITH (NOLOCK)
		ON a.wCompNo = co.wCompNo
	LEFT OUTER JOIN dbo.mUsr AS u WITH (NOLOCK)
		ON a.wUpdBy = u.RowID
	LEFT OUTER JOIN dbo.mUsr AS uu WITH (NOLOCK)
		ON a.wAuthBy = uu.RowID
	LEFT OUTER JOIN dbo.mAgent AS mg WITH (NOLOCK)
		ON a.wIntroducerCodeIn = mg.wAgentCodeIn

	WHERE @pLineGrp = '' OR a.wLineGrp = @pLineGrp
END
GO
