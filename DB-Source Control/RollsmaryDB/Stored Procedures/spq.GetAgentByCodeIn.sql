SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentByCodeIn]
(
	-- exec [spq].[GetMAgentByCodeIn] '1000000003'
	@pAgentCodeIn  AS VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON	
    ----------------------------------------------------------------------------
	----------------------------------------------------------------------------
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
			AND (
				wAgentCodeIn = ISNULL(@pAgentCodeIn, wAgentCodeIn)
				OR @pAgentCodeIn = ''
				)
		GROUP BY maaa.wAgentCodeIn
	)
	SELECT 
		a.RowID, a.wCompNo, a.wCageCodeIn, a.wGroupNo, a.wAgentNo, wAgentCode_Old, a.wAgentCode_Src, ('|'+a.wAgentCode_Src+'|'+a.wAgentCode_Old+'|') as wAgentCode_SrcStr,
		a.wAgentCode_Display, a.wAgentCode, a.wSubCode, a.wAgentCodeIn, a.wCName, a.wEName, a.wNickName, a.wSex, a.wBirthDate, a.wAddress, a.wTel, 
		a.wTelSMS, a.wTelSMS_Roll, a.wTelSMS_IOU, a.wIDType, a.wIDNo, a.wNationality, a.wProvince, a.wLang1, a.wLang2, a.wEmail, a.wRemark, a.wGroupRemark, a.wWebPassword, 
		a.wAgentLevel, a.wUpLvlAgentCodeIn, a.wIntroducerCodeIn, a.wIntroducerCodeIn2, a.wIntroducerRemark, a.wAllLevelAgentCodeIn, a.wMemberCardNo, 
		ISNULL(caa.wAuComm, 'N') AS wAuComm,
		ISNULL(caa.wAuStore, 'N') AS wAuStore,
		ISNULL(caa.wAuIOU, 'N') AS wAuIOU,
		ISNULL(caa.wAuRoom, 'N') AS wAuRoom, a.wAuTicket, a.wAuExp, a.wAuStoreBook, a.wAuOther, a.wAuOtherRemark, a.wRelateAgentCodeIn, a.wAccountType, a.wAccountType1, a.wCreateDate, 
		a.wTerminateDate, a.wStatus, a.wCurAgentCodeIn, a.wCurAgentCode, a.wType, a.wLineGrp, a.wUpdBy, a.wUpdDt, a.wStoreLock, a.wStoreNegative,
		a.wSort1, a.wSort2, a.wSort3, a.wShareJoinDate, a.wIsShareGrp, a.wShareLevel, a.wTelSMS_Exp, a.wSmsSingleRoom, a.wTelOther, a.wIntroducerStaff,
		a.wCity, a.wAuthIdentity, a.wShareGrp	
	FROM
		mAgent a 
	LEFT JOIN cteAuthAccess caa
		ON caa.wAgentCodeIn = a.wAgentCodeIn
	WHERE a.wAgentCodeIn = @pAgentCodeIn;
END
GO
