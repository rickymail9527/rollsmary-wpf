SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentByCodeIn]
(
	-- exec [spq].[GetAgentByCodeIn] '1000000003',''
	@pAgentCodeIn  AS VARCHAR(14),
	@pAppType VARCHAR(20)=''
)
AS
BEGIN
	SET NOCOUNT ON	
    ----------------------------------------------------------------------------
	----------------------------------------------------------------------------
	--for dbml
	--DECLARE @sRtnList AS  TABLE ( [RowID] bigint, [wCompNo] int, [wCageCodeIn] varchar(14), [wGroupNo] nvarchar(15), [wAgentNo] nvarchar(20), [wAgentCode_Old] nvarchar(20), [wAgentCode_Src] nvarchar(20), [wAgentCode_SrcStr] nvarchar(43), [wAgentCode_Display] nvarchar(30), [wAgentCode] nvarchar(20), [wSubCode] nvarchar(5), [wAgentCodeIn] varchar(14), [wCName] nvarchar(50), [wEName] nvarchar(40), [wNickName] nvarchar(40), [wSex] char(1), [wBirthDate] date, [wAddress] nvarchar(200), [wTel] nvarchar(150), [wTelSMS] varchar(200), [wTelSMS_Roll] varchar(200), [wTelSMS_IOU] varchar(200), [wIDType] varchar(50), [wIDNo] varchar(50), [wNationality] varchar(3), [wProvince] varchar(50), [wLang1] varchar(50), [wLang2] varchar(50), [wEmail] nvarchar(50), [wRemark] nvarchar(500), [wGroupRemark] nvarchar(2000), [wWebPassword] varchar(64), [wAgentLevel] int, [wUpLvlAgentCodeIn] varchar(14), [wIntroducerCodeIn] varchar(14), [wIntroducerCodeIn2] varchar(14), [wIntroducerRemark] nvarchar(200), [wAllLevelAgentCodeIn] varchar(200), [wMemberCardNo] varchar(50), [wAuComm] char(1), [wAuStore] char(1), [wAuIOU] char(1), [wAuRoom] char(1), [wAuTicket] char(1), [wAuExp] char(1), [wAuStoreBook] char(1), [wAuOther] char(1), [wAuOtherRemark] nvarchar(100), [wRelateAgentCodeIn] varchar(14), [wAccountType] varchar(10), [wAccountType1] varchar(10), [wCreateDate] datetime2(7), [wTerminateDate] datetime2(7), [wStatus] char(1), [wCurAgentCodeIn] varchar(14), [wCurAgentCode] nvarchar(20), [wType] varchar(50), [wLineGrp] nvarchar(10), [wUpdBy] bigint, [wUpdDt] datetime2(7), [wStoreLock] char(1), [wStoreNegative] char(1), [wSort1] nvarchar(20), [wSort2] nvarchar(20), [wSort3] nvarchar(20), [wShareJoinDate] datetime2(7), [wIsShareGrp] char(1), [wShareLevel] int, [wTelSMS_Exp] varchar(200), [wSmsSingleRoom] char(1), [wTelOther] nvarchar(200), [wIntroducerStaff] nvarchar(50), [wCity] nvarchar(20), [wAuthIdentity] varchar(10), [wShareGrp] nvarchar(10) )

	-- SELECT  *
 --    FROM    @sRtnList srl;
 --    RETURN;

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
