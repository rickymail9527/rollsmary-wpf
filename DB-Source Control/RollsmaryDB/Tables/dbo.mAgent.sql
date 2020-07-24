CREATE TABLE [dbo].[mAgent]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mAgent__wCompNo__603EDE69] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgent__wCageCod__613302A2] DEFAULT (''),
[wAgentCode] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgent__wAgentCo__622726DB] DEFAULT (''),
[wSubCode] [nvarchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wSubCode__631B4B14] DEFAULT (''),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgent__wAgentCo__640F6F4D] DEFAULT (''),
[wCName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL CONSTRAINT [DF__mAgent__wCName__2180FB33] DEFAULT (''),
[wEName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL CONSTRAINT [DF__mAgent__wEName__65F7B7BF] DEFAULT (''),
[wNickName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wNickNam__66EBDBF8] DEFAULT (''),
[wSex] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgent__wSex__67E00031] DEFAULT (''),
[wBirthDate] [date] MASKED WITH (FUNCTION = 'default()') NULL,
[wAddress] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL CONSTRAINT [DF__mAgent__wAddress__68D4246A] DEFAULT (''),
[wTel] [nvarchar] (150) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL CONSTRAINT [DF__mAgent__wTel__69C848A3] DEFAULT (''),
[wTelSMS] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL CONSTRAINT [DF__mAgent__wTelSMS__6ABC6CDC] DEFAULT (''),
[wTelSMS_Roll] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL CONSTRAINT [DF__mAgent__wTelSMS___6BB09115] DEFAULT (''),
[wIDType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wIDType__6CA4B54E] DEFAULT (''),
[wIDNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL CONSTRAINT [DF__mAgent__wIDNo__6D98D987] DEFAULT (''),
[wNationality] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wNationality] DEFAULT (''),
[wProvince] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wProvinc__6F8121F9] DEFAULT (''),
[wLang1] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wLang1__70754632] DEFAULT (''),
[wLang2] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wLang2__71696A6B] DEFAULT (''),
[wEmail] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wGroupRemark] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wGroupRe__725D8EA4] DEFAULT (''),
[wWebPassword] [varchar] (64) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wWebPass__7351B2DD] DEFAULT (''),
[wAgentLevel] [int] NOT NULL CONSTRAINT [DF__mAgent__wAgentLevel] DEFAULT ((0)),
[wUpLvlAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIntroducerCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wIntrodu__7539FB4F] DEFAULT (''),
[wIntroducerCodeIn2] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIntroducerRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAllLevelAgentCodeIn] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMemberCardNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wMemberC__762E1F88] DEFAULT (''),
[wAuComm] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wAuComm__772243C1] DEFAULT ('N'),
[wAuStore] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wAuStore__781667FA] DEFAULT ('N'),
[wAuIOU] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wAuIOU__790A8C33] DEFAULT ('N'),
[wAuRoom] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wAuRoom__79FEB06C] DEFAULT ('N'),
[wAuTicket] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wAuTicke__7AF2D4A5] DEFAULT ('N'),
[wAuExp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wAuExp__7BE6F8DE] DEFAULT ('N'),
[wAuStoreBook] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wAuStore__7CDB1D17] DEFAULT ('N'),
[wAuOther] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wAuOther__7DCF4150] DEFAULT ('N'),
[wAuOtherRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wAuOther__7EC36589] DEFAULT (''),
[wRelateAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wRelateA__7FB789C2] DEFAULT (''),
[wAccountType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wAccount__00ABADFB] DEFAULT (''),
[wAccountType1] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCreateDate] [datetime2] NOT NULL,
[wTerminateDate] [datetime2] NULL,
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgent__wStatus__019FD234] DEFAULT ('A'),
[wCurAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wCurAgen__0293F66D] DEFAULT (''),
[wCurAgentCode] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wCurAgen__03881AA6] DEFAULT (''),
[wType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wType__047C3EDF] DEFAULT (''),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mAgent__wUpdDt__05706318] DEFAULT ([dbo].[fnUTC8Now]()),
[wTelSMS_IOU] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL CONSTRAINT [DF__mAgent__wTelSMS___06648751] DEFAULT (''),
[wStoreLock] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgent__wStoreLo__0758AB8A] DEFAULT ('N'),
[wStoreNegative] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgent__wStoreNe__084CCFC3] DEFAULT ('N'),
[wSort1] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSort2] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSort3] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wShareJoinDate] [datetime2] NULL,
[wIsShareGrp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wIsShare__0940F3FC] DEFAULT ('N'),
[wShareLevel] [int] NULL,
[wStoreAmt] [numeric] (18, 6) NULL,
[wStoreNoInt] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgent__wStoreNoInt] DEFAULT ('N'),
[wTelSMS_Exp] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL CONSTRAINT [DF__mAgent__wTelSMS___0B293C6E] DEFAULT (''),
[wSmsSingleRoom] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wSmsSing__0C1D60A7] DEFAULT ('N'),
[wTelOther] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL CONSTRAINT [DF__mAgent__wTelOthe__0D1184E0] DEFAULT (''),
[wIntroducerStaff] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wIntrodu__0E05A919] DEFAULT (''),
[wAuthIdentity] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wAuthIde__0EF9CD52] DEFAULT ('AUTH'),
[wCity] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wCity__0FEDF18B] DEFAULT (''),
[wAuthBy] [bigint] NULL,
[wInternalRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wGroupNo] [nvarchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentNo] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCode_Src] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCode_Old] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wShareGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCode_Display] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wInternalUse] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wInterna__10E215C4] DEFAULT ('N'),
[wAcctType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAppliedBy] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTitle] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTitleOther] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLastName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFirstName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPinyin] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPhoneOthers] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPhoneSameAsSms] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSmsTested] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wWeibo] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wQQ] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFacebook] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOtherSocialMedia] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPostalCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStaffReferral] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSpokenLang] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSpokenOther] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wWrittenLang] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wContactMethod] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wHasNameCard] [bit] NULL,
[wDtCrt] [datetime2] NULL,
[wDtApproved] [datetime2] NULL,
[wCountry] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTempAppId] [int] NULL,
[wPassptExpiry] [date] NULL,
[wApprovedby] [bigint] NULL,
[wCrtby] [bigint] NULL,
[wCanBeElite] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wCanBeEl__11D639FD] DEFAULT ('N'),
[wIsInterestedInGoft] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wIsInter__12CA5E36] DEFAULT ('N'),
[wIsBindingMobileSunApps] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wIsBindi__13BE826F] DEFAULT ('N'),
[wIsNameCardProvided] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wIsNameC__14B2A6A8] DEFAULT ('N'),
[wOverseasVIPExp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wOversea__15A6CAE1] DEFAULT ('N'),
[wOverseasVIPExpDtl] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLevelType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wHoldStoreCashChip] [numeric] (18, 6) NULL CONSTRAINT [DF__mAgent__wHoldSto__169AEF1A] DEFAULT ((0)),
[wOperateAppsPwd] [varchar] (64) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFailCnt] [smallint] NULL,
[wOperateAppsDeviceID] [varchar] (64) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTelSMS_OpIntroducer] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wStoreNegativeAmt] [decimal] (18, 4) NULL,
[wIVRPwd] [varchar] (64) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOccupation] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAssetsReport] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOverseasTimes] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOverseasArea] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOverseasFrequency] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOtherCageCredit] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOtherCage] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOtherCageType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPost] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAuShopping] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wAuShopp__178F1353] DEFAULT ('N'),
[wTelSMS_Foreign] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCounty] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIOUContractNo] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCashIOUContractNo] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRelation] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRelativeName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRelativeDepartment] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCreateAmt] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOperateBidPwd] [varchar] (64) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPercentAgent] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPercentPlayer] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsDirectCreditAcc] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wIsDirec__1883378C] DEFAULT ('N'),
[wNoIVR] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_mAgent_wNoIVR] DEFAULT ('N'),
[wImportRid] [bigint] NULL,
[wFormNumber] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wViewGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wWeChat] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIDExpireDate] [date] NULL,
[wExpTerminate] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wExpAutoTransfer] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSMS_Remark] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wWhatsapp] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLine] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wExpireDatetime] [datetime2] NULL,
[wEliteMember] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOthersIDType] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTelebetCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsSysTelbPw] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTelbCashType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLvl2CreditContractNo] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLineGrp_CompCName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mAgent__wLineGrp__4ADDA5E2] DEFAULT (''),
[wGroupID] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgent_wGroupID] DEFAULT ('')
) ON [OLTP_DFG]
GO
DENY SELECT ([wAddress]) ON [dbo].[mAgent] TO [ITUser]
GO
DENY SELECT ([wTel]) ON [dbo].[mAgent] TO [ITUser]
GO
DENY SELECT ([wTelSMS]) ON [dbo].[mAgent] TO [ITUser]
GO
DENY SELECT ([wTelSMS_Roll]) ON [dbo].[mAgent] TO [ITUser]
GO
DENY SELECT ([wEmail]) ON [dbo].[mAgent] TO [ITUser]
GO
DENY SELECT ([wTelSMS_IOU]) ON [dbo].[mAgent] TO [ITUser]
GO
DENY SELECT ([wTelSMS_Exp]) ON [dbo].[mAgent] TO [ITUser]
GO
DENY SELECT ([wQQ]) ON [dbo].[mAgent] TO [ITUser]
GO
DENY SELECT ([wIVRPwd]) ON [dbo].[mAgent] TO [ITUser]
GO
DENY SELECT ([wWeChat]) ON [dbo].[mAgent] TO [ITUser]
GO
DENY SELECT ([wSMS_Remark]) ON [dbo].[mAgent] TO [ITUser]
GO
DENY SELECT ([wLine]) ON [dbo].[mAgent] TO [ITUser]
GO
DENY SELECT ([wAddress]) ON [dbo].[mAgent] TO [ITUserSU]
GO
DENY SELECT ([wTel]) ON [dbo].[mAgent] TO [ITUserSU]
GO
DENY SELECT ([wTelSMS]) ON [dbo].[mAgent] TO [ITUserSU]
GO
DENY SELECT ([wTelSMS_Roll]) ON [dbo].[mAgent] TO [ITUserSU]
GO
DENY SELECT ([wEmail]) ON [dbo].[mAgent] TO [ITUserSU]
GO
DENY SELECT ([wTelSMS_IOU]) ON [dbo].[mAgent] TO [ITUserSU]
GO
DENY SELECT ([wTelSMS_Exp]) ON [dbo].[mAgent] TO [ITUserSU]
GO
DENY SELECT ([wQQ]) ON [dbo].[mAgent] TO [ITUserSU]
GO
DENY SELECT ([wIVRPwd]) ON [dbo].[mAgent] TO [ITUserSU]
GO
DENY SELECT ([wWeChat]) ON [dbo].[mAgent] TO [ITUserSU]
GO
DENY SELECT ([wSMS_Remark]) ON [dbo].[mAgent] TO [ITUserSU]
GO
DENY SELECT ([wLine]) ON [dbo].[mAgent] TO [ITUserSU]
GO
DENY SELECT ([wAddress]) ON [dbo].[mAgent] TO [MDReportViewer]
GO
DENY SELECT ([wTel]) ON [dbo].[mAgent] TO [MDReportViewer]
GO
DENY SELECT ([wTelSMS]) ON [dbo].[mAgent] TO [MDReportViewer]
GO
DENY SELECT ([wTelSMS_Roll]) ON [dbo].[mAgent] TO [MDReportViewer]
GO
DENY SELECT ([wEmail]) ON [dbo].[mAgent] TO [MDReportViewer]
GO
DENY SELECT ([wTelSMS_IOU]) ON [dbo].[mAgent] TO [MDReportViewer]
GO
DENY SELECT ([wTelSMS_Exp]) ON [dbo].[mAgent] TO [MDReportViewer]
GO
DENY SELECT ([wQQ]) ON [dbo].[mAgent] TO [MDReportViewer]
GO
DENY SELECT ([wIVRPwd]) ON [dbo].[mAgent] TO [MDReportViewer]
GO
DENY SELECT ([wWeChat]) ON [dbo].[mAgent] TO [MDReportViewer]
GO
DENY SELECT ([wSMS_Remark]) ON [dbo].[mAgent] TO [MDReportViewer]
GO
DENY SELECT ([wLine]) ON [dbo].[mAgent] TO [MDReportViewer]
GO
DENY SELECT ([wAddress]) ON [dbo].[mAgent] TO [VIPReportViewer]
GO
DENY SELECT ([wTel]) ON [dbo].[mAgent] TO [VIPReportViewer]
GO
DENY SELECT ([wTelSMS]) ON [dbo].[mAgent] TO [VIPReportViewer]
GO
DENY SELECT ([wTelSMS_Roll]) ON [dbo].[mAgent] TO [VIPReportViewer]
GO
DENY SELECT ([wEmail]) ON [dbo].[mAgent] TO [VIPReportViewer]
GO
DENY SELECT ([wTelSMS_IOU]) ON [dbo].[mAgent] TO [VIPReportViewer]
GO
DENY SELECT ([wTelSMS_Exp]) ON [dbo].[mAgent] TO [VIPReportViewer]
GO
DENY SELECT ([wQQ]) ON [dbo].[mAgent] TO [VIPReportViewer]
GO
DENY SELECT ([wIVRPwd]) ON [dbo].[mAgent] TO [VIPReportViewer]
GO
DENY SELECT ([wWeChat]) ON [dbo].[mAgent] TO [VIPReportViewer]
GO
DENY SELECT ([wSMS_Remark]) ON [dbo].[mAgent] TO [VIPReportViewer]
GO
DENY SELECT ([wLine]) ON [dbo].[mAgent] TO [VIPReportViewer]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE TRIGGER [dbo].[treAgent_Label] ON [dbo].[mAgent]
WITH EXECUTE AS CALLER
FOR INSERT, UPDATE, DELETE
AS 
BEGIN
	SET NOCOUNT ON;
	DECLARE @sContext_info varbinary(128) = CONTEXT_INFO()

	IF @sContext_info IS NULL OR CAST(@sContext_info AS VARCHAR(128)) <> N'skipTableLog' BEGIN
		DECLARE @sAgentCodeIn	VARCHAR(14),
				@sRowID         BIGINT,
				@sUpdBy         BIGINT = 0,
				@sCompNo        INT = 10,
				@sSpParam_Agent	    VARCHAR(2000),
				@sSpParam_Credit	VARCHAR(2000)

		-- Insert statements for trigger here
		SELECT 
		@sAgentCodeIn = i.wAgentCodeIn,
		@sCompNo = i.wCompNo,
		@sUpdBy = ISNULL(i.wUpdBy, 0)
		FROM Inserted i


		IF @sAgentCodeIn <> '' BEGIN
			---- AgentLabel
			SET @sSpParam_Agent = '@pAgentCodeIn = '''+ @sAgentCodeIn +'''' +
								  ',@pIsUpdate = ''Y''' +
								  ',@pErrCode=@pErrCode OUTPUT' + 
								  ',@pErrMsg=@pErrMsg OUTPUT' 

			EXEC RollsMary.spa.GetRowId @sCompNo, 'eQueProcs', @sRowID OUTPUT
			INSERT INTO RollsMary.dbo.eQueProcs
			(
			    RowID,
			    wCompNo,
			    wProcsType,
			    wSpName,
			    wSpParam,
			    wStatus,
			    wCrtDt,
			    wCrtBy,
			    wUpdDt,
			    wUpdBy,
			    wResponse,
			    wPriority
			)
			VALUES
			(   @sRowID,             -- RowID - bigint
			    @sCompNo,             -- wCompNo - int
			    'SETAGENTLABEL_AGENTDATA',            -- wProcsType - varchar(50)
			    'SUNERP.util.SetAgentLabel_AGENTDATA',            -- wSpName - varchar(50)
			    @sSpParam_Agent,           -- wSpParam - nvarchar(max)
			    'O',            -- wStatus - varchar(1)
			    SYSDATETIME(), -- wCrtDt - datetime2(7)
			    @sUpdBy,             -- wCrtBy - bigint
			    SYSDATETIME(), -- wUpdDt - datetime2(7)
			    @sUpdBy,             -- wUpdBy - bigint
			    N'',           -- wResponse - nvarchar(max)
			    5              -- wPriority - int
			 )

			-- CreditLabel
			-- SetAgentLabel_Credit for 批額到期
			SET @sSpParam_Credit = '@pAgentCodeIn = '''+ @sAgentCodeIn +'''' +
								   ',@pIsUpdate = ''Y''' +
								   ',@pErrCode=@pErrCode OUTPUT' + 
								   ',@pErrMsg=@pErrMsg OUTPUT' 

			EXEC RollsMary.spa.GetRowId @sCompNo, 'eQueProcs', @sRowID OUTPUT
			INSERT INTO RollsMary.dbo.eQueProcs
			(
			    RowID,
			    wCompNo,
			    wProcsType,
			    wSpName,
			    wSpParam,
			    wStatus,
			    wCrtDt,
			    wCrtBy,
			    wUpdDt,
			    wUpdBy,
			    wResponse,
			    wPriority
			)
			VALUES
			(   @sRowID,             -- RowID - bigint
			    @sCompNo,             -- wCompNo - int
			    'SETAGENTLABEL_CREDIT',            -- wProcsType - varchar(50)
			    'SUNERP.util.SetAgentLabel_CREDIT',            -- wSpName - varchar(50)
			    @sSpParam_Credit,           -- wSpParam - nvarchar(max)
			    'O',            -- wStatus - varchar(1)
			    SYSDATETIME(), -- wCrtDt - datetime2(7)
			    @sUpdBy,             -- wCrtBy - bigint
			    SYSDATETIME(), -- wUpdDt - datetime2(7)
			    @sUpdBy,             -- wUpdBy - bigint
			    N'',           -- wResponse - nvarchar(max)
			    5              -- wPriority - int
			 )

		END
		
	END
END
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[trmAgentLog] ON [dbo].[mAgent]
WITH EXECUTE AS CALLER
FOR INSERT, UPDATE, DELETE
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sNow datetime = getdate()
	DECLARE @sContext_info varbinary(128)
        
	SET @sContext_info = CONTEXT_INFO()

	IF @sContext_info is null or cast(@sContext_info as varchar(128)) <> N'skipTableLog' BEGIN
	    DECLARE
        	@sTableName			VARCHAR(50) = '',
            @sEventType			VARCHAR(1),
    		@sCompNo			INT,
        	@sCageCodeIn		VARCHAR(14),
	        @sAgentCodeIn		VARCHAR(14),
    	    @sRowId				BIGINT,
	        @sContentOld		NVARCHAR(MAX) = '',
    	    @sContentNew		NVARCHAR(MAX) = '',
	        @sUpdBy				BIGINT,
    	    @sUpdDt				DATETIME2(6),
    		@sRtnCode			INT,
	        @pErrMsg			NVARCHAR(2000)

		SELECT
    		@sTableName = OBJECT_NAME(parent_id)
		FROM
    		sys.triggers
		WHERE
    		object_id = @@PROCID

		IF EXISTS(SELECT * FROM inserted)
			IF EXISTS(SELECT * FROM deleted)
				SELECT @sEventType = 'u'
			ELSE
				SELECT @sEventType = 'i'
		ELSE
			IF EXISTS(SELECT * FROM deleted)
				SELECT @sEventType = 'd'
			ELSE
				SELECT @sEventType = '-'

    	DECLARE curData CURSOR FOR 
        	SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt FROM inserted
            UNION
            (SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END

GO
ALTER TABLE [dbo].[mAgent] ADD CONSTRAINT [PK__mAgent__1CBC4616] PRIMARY KEY NONCLUSTERED  ([RowID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [mAgent_idx_MarkerListTran2] ON [dbo].[mAgent] ([wAgentCode], [wStatus]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [mAgent_idx4] ON [dbo].[mAgent] ([wAgentCode_Old]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [mAgent_idx5] ON [dbo].[mAgent] ([wAgentCode_Src]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
ALTER TABLE [dbo].[mAgent] ADD CONSTRAINT [mAgent_idx2] UNIQUE CLUSTERED  ([wAgentCodeIn]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [mAgent_idx9] ON [dbo].[mAgent] ([wAgentCodeIn]) INCLUDE ([wExpAutoTransfer], [wIsDirectCreditAcc], [wIVRPwd], [wLvl2CreditContractNo], [wStatus], [wType]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PK_AgentType] ON [dbo].[mAgent] ([wAgentLevel], [wType]) INCLUDE ([wAgentCodeIn], [wIntroducerCodeIn], [wIntroducerCodeIn2]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [mAgent_idx] ON [dbo].[mAgent] ([wAllLevelAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [mAgent_idx6] ON [dbo].[mAgent] ([wGroupNo], [wAgentNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
SET NUMERIC_ROUNDABORT OFF
GO
SET ANSI_PADDING ON
GO
SET ANSI_WARNINGS ON
GO
SET CONCAT_NULL_YIELDS_NULL ON
GO
SET ARITHABORT ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE UNIQUE NONCLUSTERED INDEX [UQ_mAgent_wImportRid] ON [dbo].[mAgent] ([wImportRid]) WHERE ([wImportRid] IS NOT NULL) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [mAgent_idx3] ON [dbo].[mAgent] ([wLineGrp]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [mAgent_idx7] ON [dbo].[mAgent] ([wStatus], [wType]) INCLUDE ([wAgentCode], [wAgentCode_Old], [wAgentCode_Src], [wAgentCodeIn], [wLineGrp], [wRelateAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_mAgent_11] ON [dbo].[mAgent] ([wStatus], [wType], [wAuthIdentity]) INCLUDE ([wCName], [wNickName], [wUpLvlAgentCodeIn]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_mAgent_10] ON [dbo].[mAgent] ([wType]) INCLUDE ([wAccountType], [wAgentCode_Display], [wAgentCode_Old], [wAgentCode_Src], [wAgentCodeIn], [wBirthDate], [wCName], [wLang1], [wSex], [wStatus]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [Pk_AgentType2] ON [dbo].[mAgent] ([wType]) INCLUDE ([wAgentCode], [wAgentCodeIn], [wCName], [wCreateDate], [wEName], [wLang1], [wLang2], [wTel]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [mAgent_idx8] ON [dbo].[mAgent] ([wUpLvlAgentCodeIn], [wStatus], [wType]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'AUTH,BOSS,STAFF', 'SCHEMA', N'dbo', 'TABLE', N'mAgent', 'COLUMN', N'wAuthIdentity'
GO
EXEC sp_addextendedproperty N'MS_Description', N'A-Active, T-Terminate, I-InActive', 'SCHEMA', N'dbo', 'TABLE', N'mAgent', 'COLUMN', N'wStatus'
GO
