declare @sContext_info varbinary(128)
set @sContext_info = cast('skipTableLog' as varbinary(128))
set Context_info @sContext_info	
---------------------------------------------------------------------------------------------
ALTER TABLE dbo.mAgentExt ADD wIsCompRelate VARCHAR(1) DEFAULT ''
ALTER TABLE dbo.mAgentExt ADD wAgentCodeIn_CompRelate VARCHAR(14) DEFAULT ''

---------------------------------------------------------------------------------------------
/*
	UPDATE e SET 
		wIsCompRelate = (CASE WHEN isnull(a.wType,'')='AGENT' THEN 'N' ELSE '' END) 
		,wAgentCodeIn_CompRelate = (CASE WHEN isnull(a.wType,'')='AGENT' THEN 'N' ELSE '' END)
	FROM dbo.mAgentExt e 
	LEFT JOIN mAgent a on a.wAgentCodeIn=e.wAgentCodeIn
*/

---------------------------------------------------------------------------------------------
/*
	- Create Temp DB 
	- Add Schema util
	- Import Table Data From Rollmary to Temp DB
		(refer 'Create Table Script')
		mAgent
		mAgentLevel
		mAgentExt
		mCompanyLineGrp
		mSysTable	
		mSeqNo
		mSettlePeriod
		eSettleItemSetLevel
		eSettleItemSet	
	- Import SP & Function
		util.spzChangeAgentLine
		util.spzChangeAgentLine_All
		util.spzCreateAgentSeq
		dbo.spaGetRowID
		dbo.fnSplit
		dbo.fnUTC8Now
	- Create Table Index
	- Run sp  [util].[spzAgentLine_MoveUpOneLv] 
		sp will update mAgent, mAgentExt, mAgentLevel, eSettleItemSetLevel, eSettleItemSet
*/


---------------------------------------------------------------------------------------------
/* Create Table Script
	/****** Object:  Table [dbo].[eSettleItemSet]    Script Date: 20/7/2017 9:45:51 ******/
	SET ANSI_NULLS ON
	GO
	SET QUOTED_IDENTIFIER ON
	GO
	SET ANSI_PADDING ON
	GO
	CREATE TABLE [dbo].[eSettleItemSet](
		[RowID] [bigint] NOT NULL,
		[wItemSetCodeIn] [varchar](14) NOT NULL,
		[wCompNo] [int] NOT NULL,
		[wPeriodCodeIn] [varchar](14) NOT NULL,
		[wChipCode] [varchar](10) NOT NULL CONSTRAINT [DF_eSettleItemSet_wChipCode]  DEFAULT (''),
		[wSettleType] [varchar](10) NOT NULL,
		[wType] [varchar](5) NULL,
		[wAgentCodeIn] [varchar](14) NULL,
		[wCompCodeIn] [varchar](10) NULL,
		[wAgentCodeIn01] [varchar](14) NULL,
		[wAgentCodeIn02] [varchar](14) NULL,
		[wAgentCodeIn03] [varchar](14) NULL,
		[wAgentCodeIn04] [varchar](14) NULL,
		[wAgentCodeIn05] [varchar](14) NULL,
		[wAgentCodeIn06] [varchar](14) NULL,
		[wAgentCodeIn07] [varchar](14) NULL,
		[wAgentCodeIn08] [varchar](14) NULL,
		[wAgentCodeIn09] [varchar](14) NULL,
		[wAgentCodeIn10] [varchar](14) NULL,
		[wIntroducerCodeIn01] [varchar](14) NULL,
		[wIntroducerCodeIn02] [varchar](14) NULL,
		[wRollTypeCode] [varchar](5) NULL,
		[wCompCommRate] [numeric](18, 4) NULL,
		[wCommRate01] [numeric](18, 4) NULL,
		[wCommRate02] [numeric](18, 4) NULL,
		[wCommRate03] [numeric](18, 4) NULL,
		[wCommRate04] [numeric](18, 4) NULL,
		[wCommRate05] [numeric](18, 4) NULL,
		[wCommRate06] [numeric](18, 4) NULL,
		[wCommRate07] [numeric](18, 4) NULL,
		[wCommRate08] [numeric](18, 4) NULL,
		[wCommRate09] [numeric](18, 4) NULL,
		[wCommRate10] [numeric](18, 4) NULL,
		[wIntroCommRate01] [numeric](18, 4) NULL,
		[wIntroCommRate02] [numeric](18, 4) NULL,
		[wCompDrinkRate] [numeric](18, 4) NULL,
		[wDrinkRate01] [numeric](18, 4) NULL,
		[wDrinkRate02] [numeric](18, 4) NULL,
		[wDrinkRate03] [numeric](18, 4) NULL,
		[wDrinkRate04] [numeric](18, 4) NULL,
		[wDrinkRate05] [numeric](18, 4) NULL,
		[wDrinkRate06] [numeric](18, 4) NULL,
		[wDrinkRate07] [numeric](18, 4) NULL,
		[wDrinkRate08] [numeric](18, 4) NULL,
		[wDrinkRate09] [numeric](18, 4) NULL,
		[wDrinkRate10] [numeric](18, 4) NULL,
		[wIntroDrinkRate01] [numeric](18, 4) NULL,
		[wIntroDrinkRate02] [numeric](18, 4) NULL,
		[wStatus] [char](1) NULL,
		[wUpdBy] [bigint] NOT NULL,
		[wUpdDt] [datetime2](7) NOT NULL DEFAULT ([dbo].[fnUTC8Now]()),
		[wDrinkToCashRate] [numeric](18, 4) NULL,
		[wDrinkPeriod] [int] NULL DEFAULT ((0)),
		[wDrinkStatus] [char](1) NULL,
		[wUpdBy_Drink] [bigint] NOT NULL,
		[wUpdDt_Drink] [datetime2](7) NOT NULL,
		[wEffectYearMth] [varchar](6) NULL DEFAULT (''),
		[wExpireYearMth] [varchar](6) NULL DEFAULT (''),
		[wDrinkToCashRate_Share] [numeric](18, 4) NULL DEFAULT ((0)),
		[wLineGrp] [nvarchar](10) NULL CONSTRAINT [DF__eSettleIt__wLine__7CA7A99B]  DEFAULT (''),
		[wAgentLevel01] [int] NULL,
		[wAgentLevel02] [int] NULL,
		[wAgentLevel03] [int] NULL,
		[wAgentLevel04] [int] NULL,
		[wAgentLevel05] [int] NULL,
		[wAgentLevel06] [int] NULL,
		[wAgentLevel07] [int] NULL,
		[wAgentLevel08] [int] NULL,
		[wAgentLevel09] [int] NULL,
		[wAgentLevel10] [int] NULL,
		[wCurrCode] [varchar](3) NULL,
		[wFxRate] [numeric](12, 6) NULL,
		[wSettleCurrCode] [varchar](3) NULL,
		[wRemark] [nvarchar](100) NULL,
		[wPlayType] [varchar](10) NULL,
		[wCageCodeIn] [varchar](14) NOT NULL CONSTRAINT [DF_eSettleItemSet_wCageCodeIn]  DEFAULT (''),
	 CONSTRAINT [PK__eSettleItemSetAll] PRIMARY KEY CLUSTERED 
	(
		[RowID] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	) ON [PRIMARY]

	GO
	SET ANSI_PADDING ON
	GO
	/****** Object:  Table [dbo].[eSettleItemSetLevel]    Script Date: 20/7/2017 9:45:51 ******/
	SET ANSI_NULLS ON
	GO
	SET QUOTED_IDENTIFIER ON
	GO
	SET ANSI_PADDING ON
	GO
	CREATE TABLE [dbo].[eSettleItemSetLevel](
		[RowID] [bigint] NOT NULL,
		[wAgentCodeIn] [varchar](14) NOT NULL,
		[wLvlAgentCodeIn] [varchar](14) NOT NULL,
		[wAgentLevel] [int] NOT NULL,
		[wType] [varchar](6) NULL,
		[wEffectYearMth] [varchar](6) NULL,
		[wExpireYearMth] [varchar](6) NULL,
		[wIsShareGrp] [char](1) NULL,
		[wShareLevel] [int] NULL,
	 CONSTRAINT [eSettleItemSetLevel_pk] PRIMARY KEY CLUSTERED 
	(
		[RowID] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	) ON [PRIMARY]

	GO
	SET ANSI_PADDING ON
	GO
	/****** Object:  Table [dbo].[mAgent]    Script Date: 20/7/2017 9:45:51 ******/
	SET ANSI_NULLS ON
	GO
	SET QUOTED_IDENTIFIER ON
	GO
	SET ANSI_PADDING ON
	GO
	CREATE TABLE [dbo].[mAgent](
		[RowID] [bigint] NOT NULL,
		[wCompNo] [int] NOT NULL DEFAULT ((0)),
		[wCageCodeIn] [varchar](14) NOT NULL DEFAULT (''),
		[wAgentCode] [nvarchar](20) NOT NULL DEFAULT (''),
		[wSubCode] [nvarchar](5) NULL DEFAULT (''),
		[wAgentCodeIn] [varchar](14) NOT NULL DEFAULT (''),
		[wCName] [nvarchar](30) NULL DEFAULT (''),
		[wEName] [nvarchar](40) NULL DEFAULT (''),
		[wNickName] [nvarchar](40) NULL DEFAULT (''),
		[wSex] [char](1) NOT NULL DEFAULT (''),
		[wBirthDate] [date] NULL,
		[wAddress] [nvarchar](200) NULL DEFAULT (''),
		[wTel] [nvarchar](150) NULL DEFAULT (''),
		[wTelSMS] [varchar](200) NULL DEFAULT (''),
		[wTelSMS_Roll] [varchar](200) NULL DEFAULT (''),
		[wIDType] [varchar](50) NULL DEFAULT (''),
		[wIDNo] [varchar](50) NULL DEFAULT (''),
		[wNationality] [varchar](3) NULL CONSTRAINT [DF__mAgent__wNationality]  DEFAULT (''),
		[wProvince] [varchar](50) NULL DEFAULT (''),
		[wLang1] [varchar](50) NULL DEFAULT (''),
		[wLang2] [varchar](50) NULL DEFAULT (''),
		[wEmail] [nvarchar](50) NULL,
		[wRemark] [nvarchar](500) NULL,
		[wGroupRemark] [nvarchar](2000) NULL DEFAULT (''),
		[wWebPassword] [varchar](64) NULL DEFAULT (''),
		[wAgentLevel] [int] NOT NULL CONSTRAINT [DF__mAgent__wAgentLevel]  DEFAULT ((0)),
		[wUpLvlAgentCodeIn] [varchar](14) NULL,
		[wIntroducerCodeIn] [varchar](14) NULL DEFAULT (''),
		[wIntroducerCodeIn2] [varchar](14) NULL,
		[wIntroducerRemark] [nvarchar](200) NULL,
		[wAllLevelAgentCodeIn] [varchar](200) NULL,
		[wMemberCardNo] [varchar](50) NULL DEFAULT (''),
		[wAuComm] [char](1) NULL DEFAULT ('N'),
		[wAuStore] [char](1) NULL DEFAULT ('N'),
		[wAuIOU] [char](1) NULL DEFAULT ('N'),
		[wAuRoom] [char](1) NULL DEFAULT ('N'),
		[wAuTicket] [char](1) NULL DEFAULT ('N'),
		[wAuExp] [char](1) NULL DEFAULT ('N'),
		[wAuStoreBook] [char](1) NULL DEFAULT ('N'),
		[wAuOther] [char](1) NULL DEFAULT ('N'),
		[wAuOtherRemark] [nvarchar](100) NULL DEFAULT (''),
		[wRelateAgentCodeIn] [varchar](14) NULL DEFAULT (''),
		[wAccountType] [varchar](10) NULL DEFAULT (''),
		[wAccountType1] [varchar](10) NULL,
		[wCreateDate] [datetime2](7) NOT NULL,
		[wTerminateDate] [datetime2](7) NULL,
		[wLineGrp] [nvarchar](10) NULL,
		[wStatus] [char](1) NOT NULL DEFAULT ('A'),
		[wCurAgentCodeIn] [varchar](14) NULL DEFAULT (''),
		[wCurAgentCode] [nvarchar](20) NULL DEFAULT (''),
		[wType] [varchar](50) NULL DEFAULT (''),
		[wUpdBy] [bigint] NULL,
		[wUpdDt] [datetime2](7) NULL DEFAULT ([dbo].[fnUTC8Now]()),
		[wTelSMS_IOU] [varchar](200) NULL DEFAULT (''),
		[wStoreLock] [char](1) NOT NULL DEFAULT ('N'),
		[wStoreNegative] [char](1) NOT NULL DEFAULT ('N'),
		[wSort1] [nvarchar](20) NULL,
		[wSort2] [nvarchar](20) NULL,
		[wSort3] [nvarchar](20) NULL,
		[wShareJoinDate] [datetime2](7) NULL,
		[wIsShareGrp] [char](1) NULL DEFAULT ('N'),
		[wShareLevel] [int] NULL,
		[wStoreAmt] [numeric](18, 6) NULL,
		[wStoreNoInt] [varchar](1) NOT NULL CONSTRAINT [DF__mAgent__wStoreNoInt]  DEFAULT ('N'),
		[wTelSMS_Exp] [varchar](200) NULL DEFAULT (''),
		[wSmsSingleRoom] [char](1) NULL DEFAULT ('N'),
		[wTelOther] [nvarchar](200) NULL DEFAULT (''),
		[wIntroducerStaff] [nvarchar](50) NULL DEFAULT (''),
		[wAuthIdentity] [varchar](10) NULL DEFAULT ('AUTH'),
		[wCity] [nvarchar](20) NULL DEFAULT (''),
		[wAuthBy] [bigint] NULL,
		[wInternalRemark] [nvarchar](200) NULL,
		[wGroupNo] [nvarchar](15) NULL,
		[wAgentNo] [nvarchar](20) NULL,
		[wAgentCode_Src] [nvarchar](20) NULL,
		[wAgentCode_Old] [nvarchar](20) NULL,
		[wShareGrp] [nvarchar](10) NULL,
		[wAgentCode_Display] [nvarchar](30) NULL,
		[wInternalUse] [char](1) NULL DEFAULT ('N'),
		[wAcctType] [varchar](30) NULL,
		[wAppliedBy] [nvarchar](30) NULL,
		[wTitle] [nvarchar](30) NULL,
		[wTitleOther] [nvarchar](30) NULL,
		[wLastName] [nvarchar](30) NULL,
		[wFirstName] [nvarchar](30) NULL,
		[wPinyin] [nvarchar](30) NULL,
		[wPhoneOthers] [nvarchar](30) NULL,
		[wPhoneSameAsSms] [nvarchar](30) NULL,
		[wSmsTested] [varchar](10) NULL,
		[wWeibo] [nvarchar](30) NULL,
		[wQQ] [varchar](30) NULL,
		[wFacebook] [nvarchar](30) NULL,
		[wOtherSocialMedia] [nvarchar](30) NULL,
		[wPostalCode] [varchar](50) NULL,
		[wStaffReferral] [nvarchar](30) NULL,
		[wSpokenLang] [varchar](50) NULL,
		[wSpokenOther] [nvarchar](50) NULL,
		[wWrittenLang] [varchar](50) NULL,
		[wContactMethod] [varchar](50) NULL,
		[wHasNameCard] [bit] NULL,
		[wDtCrt] [datetime2](7) NULL,
		[wDtApproved] [datetime2](7) NULL,
		[wCountry] [nvarchar](50) NULL,
		[wTempAppId] [int] NULL,
		[wPassptExpiry] [date] NULL,
		[wApprovedby] [bigint] NULL,
		[wCrtby] [bigint] NULL,
		[wCanBeElite] [char](1) NULL DEFAULT ('N'),
		[wIsInterestedInGoft] [char](1) NULL DEFAULT ('N'),
		[wIsBindingMobileSunApps] [char](1) NULL DEFAULT ('N'),
		[wIsNameCardProvided] [char](1) NULL DEFAULT ('N'),
		[wOverseasVIPExp] [char](1) NULL DEFAULT ('N'),
		[wOverseasVIPExpDtl] [nvarchar](50) NULL,
		[wAgentType] [varchar](15) NULL,
		[wLevelType] [varchar](50) NULL,
		[wHoldStoreCashChip] [numeric](18, 6) NULL DEFAULT ((0)),
		[wOperateAppsPwd] [varchar](64) NULL,
		[wFailCnt] [smallint] NULL,
		[wOperateAppsDeviceID] [varchar](64) NULL,
		[wTelSMS_OpIntroducer] [varchar](200) NULL,
		[wStoreNegativeAmt] [decimal](18, 4) NULL,
		[wIVRPwd] [varchar](64) NULL,
		[wOccupation] [nvarchar](50) NULL,
		[wAssetsReport] [nvarchar](100) NULL,
		[wOverseasTimes] [varchar](50) NULL,
		[wOverseasArea] [nvarchar](200) NULL,
		[wOverseasFrequency] [nvarchar](30) NULL,
		[wOtherCageCredit] [nvarchar](50) NULL,
		[wOtherCage] [nvarchar](200) NULL,
		[wOtherCageType] [varchar](50) NULL,
		[wPost] [nvarchar](50) NULL,
		[wAuShopping] [char](1) NULL DEFAULT ('N'),
		[wTelSMS_Foreign] [varchar](200) NULL,
		[wCounty] [nvarchar](50) NULL,
		[wIOUContractNo] [nvarchar](50) NULL,
		[wCashIOUContractNo] [nvarchar](50) NULL,
		[wRelation] [nvarchar](50) NULL,
		[wRelativeName] [nvarchar](30) NULL,
		[wRelativeDepartment] [nvarchar](50) NULL,
		[wAgentCreateAmt] [nvarchar](20) NULL,
		[wOperateBidPwd] [varchar](64) NULL,
		[wPercentAgent] [nvarchar](20) NULL,
		[wPercentPlayer] [nvarchar](20) NULL,
		[wIsDirectCreditAcc] [char](1) NULL DEFAULT ('N'),
		[wNoIVR] [varchar](1) NULL CONSTRAINT [DF_mAgent_wNoIVR]  DEFAULT ('N'),
		[wImportRid] [bigint] NULL,
		[wFormNumber] [varchar](20) NULL,
		[wViewGrp] [nvarchar](10) NULL,
		[wWeChat] [nvarchar](30) NULL,
		[wIDExpireDate] [date] NULL,
		[wExpTerminate] [char](1) NULL,
		[wExpAutoTransfer] [char](1) NULL,
		[wSMS_Remark] [nvarchar](50) NULL,
		[wWhatsapp] [varchar](50) NULL,
		[wLine] [varchar](50) NULL,
		[wExpireDatetime] [datetime2](7) NULL,
		[wEliteMember] [varchar](15) NULL,
		[wOthersIDType] [nvarchar](50) NULL,
		[wTelebetCurrCode] [varchar](3) NULL,
		[wIsSysTelbPw] [char](1) NULL,
		[wTelbCashType] [varchar](10) NULL,
		[wLvl2CreditContractNo] [nvarchar](100) NULL,
	 CONSTRAINT [PK__mAgent__1CBC4616] PRIMARY KEY NONCLUSTERED 
	(
		[RowID] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
	 CONSTRAINT [mAgent_idx2] UNIQUE CLUSTERED 
	(
		[wAgentCodeIn] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	) ON [PRIMARY]

	GO
	SET ANSI_PADDING ON
	GO
	/****** Object:  Table [dbo].[mAgentExt]    Script Date: 20/7/2017 9:45:51 ******/
	SET ANSI_NULLS ON
	GO
	SET QUOTED_IDENTIFIER ON
	GO
	SET ANSI_PADDING ON
	GO
	CREATE TABLE [dbo].[mAgentExt](
		[wAgentCodeIn] [varchar](14) NOT NULL,
		[wOutsideCreditRemark] [nvarchar](100) NULL,
		[wIntroducerCredit] [nvarchar](20) NULL,
		[wUpdBy] [bigint] NOT NULL,
		[wUpdDt] [datetime2](7) NOT NULL DEFAULT ([dbo].[fnUTC8Now]()),
		[wStopM] [char](1) NOT NULL DEFAULT ('N'),
		[wStopSettleTran] [char](1) NOT NULL DEFAULT ('N'),
		[wCreditBlackList] [char](1) NOT NULL DEFAULT ('N'),
		[wLastSettleDt] [datetime2](7) NULL,
		[wLastOverdueSettleDt] [datetime2](7) NULL,
		[wExpCreditAmt] [numeric](18, 4) NULL CONSTRAINT [DF_mAgentExt_wChip_Win]  DEFAULT ((0)),
		[wStopExp] [char](1) NOT NULL CONSTRAINT [DF_mAgentExt_wStopExp]  DEFAULT ('N'),
		[wExpAutoPay] [char](1) NOT NULL CONSTRAINT [DF_mAgentExt_wExpAutoPay]  DEFAULT ('N'),
		[wMarketLevelType] [varchar](20) NOT NULL CONSTRAINT [DF_mAgentExt_wExpAutoPay1]  DEFAULT ('EMPTY'),
		[wAccAppFormData] [nvarchar](max) NULL,
		[wAccAppFormSignRID] [bigint] NULL,
		[wSmallAmount] [char](1) NOT NULL CONSTRAINT [DF_mAgentExt_wSmallAmount]  DEFAULT ('N'),
		[wRollSMSUnderAgent] [char](1) NOT NULL CONSTRAINT [DF_mAgentExt_wRollSMSUnderAgent]  DEFAULT ('N'),
		[wDownloadSunCityApp] [char](1) NOT NULL CONSTRAINT [DF_mAgentExt_wDownloadSunCityApp]  DEFAULT ('N'),
		[wSubscribeSunCity] [char](1) NOT NULL CONSTRAINT [DF_mAgentExt_wSubscribeSunCity]  DEFAULT ('N'),
		[wIntroSunChat] [char](1) NOT NULL CONSTRAINT [DF_mAgentExt_wIntroSunChat]  DEFAULT ('N'),
		[wDoNotDistrubList] [char](1) NOT NULL CONSTRAINT [DF_mAgentExt_wDoNotDistrubList]  DEFAULT ('N'),
		[wCardValidFrom] [datetime2](7) NULL,
		[wFirstChoiceMessage] [varchar](36) NOT NULL CONSTRAINT [DF_mAgentExt_wFirstChoiceMessage]  DEFAULT ('0'),
		[wMembershipClubRemark] [nvarchar](300) NOT NULL CONSTRAINT [DF_mAgentExt_wMembershipClubRemark]  DEFAULT (''),
		[wStopMRecoverCount] [int] NOT NULL CONSTRAINT [DF__mAgentExt__wStop__6BE7FD44]  DEFAULT ((0)),
		[wInternalUse] [char](1) NOT NULL CONSTRAINT [DF_mAgentExt_wInternalUse]  DEFAULT ('N'),
		[wPlaceOfIssue] [varchar](14) NOT NULL CONSTRAINT [DF_mAgentExt_wPlaceOfIssue]  DEFAULT (''),
		[wBindingSunAppTel] [nvarchar](300) NOT NULL CONSTRAINT [DF_mAgentExt_wBindingSunAppTel]  DEFAULT (''),
		[wIsSupremacy] [char](1) NOT NULL CONSTRAINT [DF_mAgentExt_IsSupremacy]  DEFAULT ('N'),
		[wStoreOutPeriodLimit] [char](1) NOT NULL CONSTRAINT [DF_mAgentExt_wStoreOutPeriodLimit]  DEFAULT ('N'),
		[wStoreOutPeriodLimitAmt] [numeric](18, 4) NOT NULL CONSTRAINT [DF_mAgentExt_wStoreOutPeriodLimitAmt]  DEFAULT ((0)),
		[wStoreOutOneTimeLimit] [char](1) NOT NULL CONSTRAINT [DF_mAgentExt_wStoreOutOneTimeLimit]  DEFAULT ('N'),
		[wStoreOutOneTimeLimitAmt] [numeric](18, 4) NOT NULL CONSTRAINT [DF_mAgentExt_wStoreOutOneTimeLimitAmt]  DEFAULT ((0)),
		[wIsManualAgentType] [char](1) NOT NULL CONSTRAINT [DF_mAgentExt_wIsManualAgentType]  DEFAULT (''),
		[wIsPatron] [char](1) NOT NULL CONSTRAINT [DF_mAgentExt_wIsPatron]  DEFAULT (''),
		[wIsMDCount] [char](1) NOT NULL CONSTRAINT [DF_mAgentExt_wIsMDCount]  DEFAULT ('N'),
		[wMDAdjust] [numeric](12, 6) NOT NULL CONSTRAINT [DF_mAgentExt_wMDAdjust]  DEFAULT ((100)),
		[wIsNewsSubscripted] [char](1) NOT NULL CONSTRAINT [DF_mAgentExt_wIsNewsSubscripted]  DEFAULT ('N'),
		[wIsIntroSunChat] [char](1) NOT NULL CONSTRAINT [DF_mAgentExt_wIsIntroSunChar]  DEFAULT ('N'),
		[wIsOnDontDisturbList] [char](1) NOT NULL CONSTRAINT [DF_mAgentExt_wIsOnDontDisturbList]  DEFAULT ('N'),
		[wAgentTypeRemark] [nvarchar](500) NOT NULL CONSTRAINT [DF_mAgentExt_wAgentType]  DEFAULT (''),
		[wExtGrpProfitRate] [numeric](12, 6) NOT NULL CONSTRAINT [DF_mAgentExt_wExtGrpProfitRate]  DEFAULT ('0'),
		[wIsExtGrp] [char](1) NOT NULL CONSTRAINT [DF_mAgentExt_wIsExtGrp]  DEFAULT ('N'),
		[wLabelCashSecretPlay] [char](1) NOT NULL CONSTRAINT [DF_mAgentExt_wLabelCashSecretPlay]  DEFAULT ('N'),
		[wLabelCreditSecretPlay] [char](1) NOT NULL CONSTRAINT [DF_mAgentExt_wLabelCreditSecretPlay]  DEFAULT ('N'),
		[wLabelIsFreeMargin] [char](1) NOT NULL CONSTRAINT [DF_mAgentExt_wLabelIsFreeMargin]  DEFAULT ('N'),
		[wIsFamous] [char](1) NOT NULL CONSTRAINT [DF__mAgentExt__wIsFa__29D1B7D2]  DEFAULT ('N'),
		[wSunAppTransferLimit] [numeric](18, 4) NOT NULL CONSTRAINT [DF__mAgentExt__wSunA__2AC5DC0B]  DEFAULT ((200000)),
		[wIsSpecApprovedCredit] [char](1) NOT NULL CONSTRAINT [DF__mAgentExt__wIsSp__73409CF7]  DEFAULT ('N'),
		[wProvinceCode] [varchar](14) NOT NULL CONSTRAINT [DF_mAgentExt_wProvinceCode]  DEFAULT (''),
		[wCityCode] [varchar](14) NOT NULL CONSTRAINT [DF_mAgentExt_wCityCode]  DEFAULT (''),
		[wCountyCode] [varchar](14) NOT NULL CONSTRAINT [DF_mAgentExt_wCountyCode]  DEFAULT (''),
		[wStreetCode] [varchar](14) NOT NULL CONSTRAINT [DF_mAgentExt_wStreetCode]  DEFAULT (''),
		[wIsCompRelate] [varchar](1) NOT NULL CONSTRAINT [DF_mAgentExt_wIsCompRelate]  DEFAULT (''),
		[wAgentCodeIn_CompRelate] [varchar](14) NOT NULL CONSTRAINT [DF__mAgentExt__wAgen__508C5D97]  DEFAULT (''),
	PRIMARY KEY CLUSTERED 
	(
		[wAgentCodeIn] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

	GO
	SET ANSI_PADDING ON
	GO
	/****** Object:  Table [dbo].[mAgentLevel]    Script Date: 20/7/2017 9:45:51 ******/
	SET ANSI_NULLS ON
	GO
	SET QUOTED_IDENTIFIER ON
	GO
	SET ANSI_PADDING ON
	GO
	CREATE TABLE [dbo].[mAgentLevel](
		[RowID] [bigint] NOT NULL,
		[wAgentCodeIn] [varchar](14) NOT NULL,
		[wAgentLevel] [int] NOT NULL,
		[wLvlAgentCodeIn] [varchar](14) NOT NULL,
		[wType] [varchar](10) NULL,
		[wEffectYearMth] [varchar](6) NULL DEFAULT (''),
		[wExpireYearMth] [varchar](6) NULL DEFAULT (''),
		[wIsShareGrp] [char](1) NULL DEFAULT ('N'),
		[wShareLevel] [int] NULL,
		[wGroupHasCapital] [bit] NULL DEFAULT ((0)),
	 CONSTRAINT [mAgentLevel_pk] PRIMARY KEY CLUSTERED 
	(
		[RowID] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	) ON [PRIMARY]

	GO
	SET ANSI_PADDING ON
	GO
	/****** Object:  Table [dbo].[mCompanyLineGrp]    Script Date: 20/7/2017 9:45:51 ******/
	SET ANSI_NULLS ON
	GO
	SET QUOTED_IDENTIFIER ON
	GO
	SET ANSI_PADDING ON
	GO
	CREATE TABLE [dbo].[mCompanyLineGrp](
		[RowID] [int] IDENTITY(1,1) NOT NULL,
		[wCompNo] [int] NOT NULL,
		[wLineGrp] [nvarchar](10) NULL,
		[wEffectYearMth] [varchar](6) NULL,
		[wExpireYearMth] [varchar](6) NULL,
		[wSettleExcludeLineGrp] [nvarchar](40) NULL,
		[wSettleSetCopyTo] [varchar](100) NULL,
		[wInstantComm] [numeric](18, 4) NULL DEFAULT ((0)),
		[wHaveCounter] [smallint] NULL DEFAULT ((0)),
		[wCounterExcludeLineGrp] [nvarchar](20) NULL,
		[wSwitchSiteTo] [varchar](40) NULL,
		[wLineGrpCompCName] [nvarchar](40) NULL,
		[wPlaceExcludeLineGrp] [nvarchar](20) NULL,
		[wLineGrpCompEName] [nvarchar](50) NULL,
		[wIsTelbSite] [char](1) NOT NULL,
		[wCompCName_IOU] [nvarchar](40) NOT NULL CONSTRAINT [DF_mCompanyLineGrp_wCompCName_IOU]  DEFAULT (''),
		[wCageCodeIn] [varchar](14) NOT NULL CONSTRAINT [DF_mCompanyLineGrp_wCageCodeIn]  DEFAULT (''),
	 CONSTRAINT [PK__mCompanyLineGrp] PRIMARY KEY CLUSTERED 
	(
		[RowID] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	) ON [PRIMARY]

	GO
	SET ANSI_PADDING ON
	GO
	/****** Object:  Table [dbo].[mSeqNo]    Script Date: 20/7/2017 9:45:51 ******/
	SET ANSI_NULLS ON
	GO
	SET QUOTED_IDENTIFIER ON
	GO
	SET ANSI_PADDING ON
	GO
	CREATE TABLE [dbo].[mSeqNo](
		[RowID] [int] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
		[wCompNo] [int] NOT NULL DEFAULT ((0)),
		[wTableCode] [varchar](50) NULL DEFAULT (''),
		[wSeqNo] [bigint] NOT NULL DEFAULT ((0)),
		[wPrefix] [varchar](5) NULL,
	 CONSTRAINT [PK__mSeqNo__0BC6C43E] PRIMARY KEY NONCLUSTERED 
	(
		[RowID] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	) ON [PRIMARY]

	GO
	SET ANSI_PADDING ON
	GO
	SET ANSI_PADDING ON

	GO
	/****** Object:  Index [PI_mSeqNo01]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE CLUSTERED INDEX [PI_mSeqNo01] ON [dbo].[mSeqNo]
	(
		[wCompNo] ASC,
		[wTableCode] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = OFF) ON [PRIMARY]
	GO
	/****** Object:  Table [dbo].[mSettlePeriod]    Script Date: 20/7/2017 9:45:51 ******/
	SET ANSI_NULLS ON
	GO
	SET QUOTED_IDENTIFIER ON
	GO
	SET ANSI_PADDING ON
	GO
	CREATE TABLE [dbo].[mSettlePeriod](
		[RowID] [bigint] NOT NULL,
		[wCompNo] [int] NOT NULL DEFAULT ((0)),
		[wPeriodCodeIn] [varchar](14) NOT NULL,
		[wYear] [varchar](4) NOT NULL CONSTRAINT [DF__mSettlePe__wYear__3335971A]  DEFAULT (''),
		[wMonth] [varchar](2) NOT NULL CONSTRAINT [DF__mSettlePe__wMont__3429BB53]  DEFAULT (''),
		[wPeriod] [varchar](2) NOT NULL DEFAULT (''),
		[wStartDate] [date] NOT NULL,
		[wEndDate] [date] NOT NULL,
		[wStartDateTime] [datetime2](7) NULL,
		[wEndDateTime] [datetime2](7) NULL,
		[wUpdBy] [bigint] NOT NULL,
		[wUpdDt] [datetime2](7) NOT NULL DEFAULT ([dbo].[fnUTC8Now]()),
		[wCageCodeIn] [varchar](14) NOT NULL CONSTRAINT [DF_mSettlePeriod_wCageCodeIn]  DEFAULT (''),
	 CONSTRAINT [PK__mSettlePeriod__30592A6F] PRIMARY KEY CLUSTERED 
	(
		[RowID] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	) ON [PRIMARY]

	GO
	SET ANSI_PADDING ON
	GO
	/****** Object:  Table [dbo].[mSysTable]    Script Date: 20/7/2017 9:45:51 ******/
	SET ANSI_NULLS ON
	GO
	SET QUOTED_IDENTIFIER ON
	GO
	SET ANSI_PADDING ON
	GO
	CREATE TABLE [dbo].[mSysTable](
		[RowID] [int] IDENTITY(1,1) NOT NULL,
		[wItemCode] [varchar](50) NULL DEFAULT (''),
		[wDesc] [nvarchar](100) NULL DEFAULT (''),
		[wValue] [nvarchar](3000) NULL DEFAULT (''),
		[wType] [varchar](10) NULL DEFAULT (''),
		[wCompNo] [int] NULL DEFAULT ((0)),
		[wIsEditByUser] [smallint] NULL DEFAULT ((1)),
		[wLocationGrp] [varchar](15) NOT NULL DEFAULT (''),
	 CONSTRAINT [PK__mSysTable__797309D9] PRIMARY KEY CLUSTERED 
	(
		[RowID] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	) ON [PRIMARY]

	GO
	SET ANSI_PADDING ON
	GO
	SET ANSI_PADDING ON

	GO
	/****** Object:  Index [PK_CompEffect]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE NONCLUSTERED INDEX [PK_CompEffect] ON [dbo].[eSettleItemSet]
	(
		[wCompNo] ASC,
		[wEffectYearMth] ASC,
		[wExpireYearMth] ASC,
		[wRollTypeCode] ASC,
		[wType] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	SET ANSI_PADDING ON

	GO
	/****** Object:  Index [PK_CompPeriodAgent]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE NONCLUSTERED INDEX [PK_CompPeriodAgent] ON [dbo].[eSettleItemSet]
	(
		[wCompNo] ASC,
		[wPeriodCodeIn] ASC,
		[wAgentCodeIn] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	SET ANSI_PADDING ON

	GO
	/****** Object:  Index [PK_RollTypeAgent]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE NONCLUSTERED INDEX [PK_RollTypeAgent] ON [dbo].[eSettleItemSet]
	(
		[wAgentCodeIn] ASC,
		[wCompNo] ASC,
		[wRollTypeCode] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	SET ANSI_PADDING ON

	GO
	/****** Object:  Index [PK_TypeComp]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE NONCLUSTERED INDEX [PK_TypeComp] ON [dbo].[eSettleItemSet]
	(
		[wType] ASC,
		[wCompNo] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	SET ANSI_PADDING ON

	GO
	/****** Object:  Index [PI_eSettleItemSetLevel01]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE NONCLUSTERED INDEX [PI_eSettleItemSetLevel01] ON [dbo].[eSettleItemSetLevel]
	(
		[wAgentCodeIn] ASC,
		[wLvlAgentCodeIn] ASC,
		[wEffectYearMth] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	SET ANSI_PADDING ON

	GO
	/****** Object:  Index [PI_eSettleItemSetLevel02]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE NONCLUSTERED INDEX [PI_eSettleItemSetLevel02] ON [dbo].[eSettleItemSetLevel]
	(
		[wLvlAgentCodeIn] ASC,
		[wAgentCodeIn] ASC,
		[wEffectYearMth] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	SET ANSI_PADDING ON

	GO
	/****** Object:  Index [mAgent_idx]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE NONCLUSTERED INDEX [mAgent_idx] ON [dbo].[mAgent]
	(
		[wAllLevelAgentCodeIn] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	SET ANSI_PADDING ON

	GO
	/****** Object:  Index [mAgent_idx_MarkerListTran2]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE NONCLUSTERED INDEX [mAgent_idx_MarkerListTran2] ON [dbo].[mAgent]
	(
		[wAgentCode] ASC,
		[wStatus] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	SET ANSI_PADDING ON

	GO
	/****** Object:  Index [mAgent_idx3]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE NONCLUSTERED INDEX [mAgent_idx3] ON [dbo].[mAgent]
	(
		[wLineGrp] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	SET ANSI_PADDING ON

	GO
	/****** Object:  Index [mAgent_idx4]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE NONCLUSTERED INDEX [mAgent_idx4] ON [dbo].[mAgent]
	(
		[wAgentCode_Old] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	SET ANSI_PADDING ON

	GO
	/****** Object:  Index [mAgent_idx5]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE NONCLUSTERED INDEX [mAgent_idx5] ON [dbo].[mAgent]
	(
		[wAgentCode_Src] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	SET ANSI_PADDING ON

	GO
	/****** Object:  Index [mAgent_idx6]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE NONCLUSTERED INDEX [mAgent_idx6] ON [dbo].[mAgent]
	(
		[wGroupNo] ASC,
		[wAgentNo] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	SET ANSI_PADDING ON

	GO
	/****** Object:  Index [mAgent_idx7]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE NONCLUSTERED INDEX [mAgent_idx7] ON [dbo].[mAgent]
	(
		[wStatus] ASC,
		[wType] ASC
	)
	INCLUDE ( 	[wAgentCode],
		[wAgentCode_Old],
		[wAgentCode_Src],
		[wAgentCodeIn],
		[wLineGrp],
		[wRelateAgentCodeIn]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	SET ANSI_PADDING ON

	GO
	/****** Object:  Index [mAgent_idx8]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE NONCLUSTERED INDEX [mAgent_idx8] ON [dbo].[mAgent]
	(
		[wUpLvlAgentCodeIn] ASC,
		[wStatus] ASC,
		[wType] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	SET ANSI_PADDING ON

	GO
	/****** Object:  Index [mAgent_idx9]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE NONCLUSTERED INDEX [mAgent_idx9] ON [dbo].[mAgent]
	(
		[wAgentCodeIn] ASC
	)
	INCLUDE ( 	[wExpAutoTransfer],
		[wIsDirectCreditAcc],
		[wIVRPwd],
		[wLvl2CreditContractNo],
		[wStatus],
		[wType]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	SET ANSI_PADDING ON

	GO
	/****** Object:  Index [PK_AgentType]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE NONCLUSTERED INDEX [PK_AgentType] ON [dbo].[mAgent]
	(
		[wAgentLevel] ASC,
		[wType] ASC
	)
	INCLUDE ( 	[wAgentCodeIn],
		[wIntroducerCodeIn],
		[wIntroducerCodeIn2]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	SET ANSI_PADDING ON

	GO
	/****** Object:  Index [Pk_AgentType2]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE NONCLUSTERED INDEX [Pk_AgentType2] ON [dbo].[mAgent]
	(
		[wType] ASC
	)
	INCLUDE ( 	[wAgentCode],
		[wAgentCodeIn],
		[wCName],
		[wCreateDate],
		[wEName],
		[wLang1],
		[wLang2],
		[wTel]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	/****** Object:  Index [UQ_mAgent_wImportRid]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE UNIQUE NONCLUSTERED INDEX [UQ_mAgent_wImportRid] ON [dbo].[mAgent]
	(
		[wImportRid] ASC
	)
	WHERE ([wImportRid] IS NOT NULL)
	WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	SET ANSI_PADDING ON

	GO
	/****** Object:  Index [mAgentExt_idx]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE NONCLUSTERED INDEX [mAgentExt_idx] ON [dbo].[mAgentExt]
	(
		[wAgentCodeIn] ASC
	)
	INCLUDE ( 	[wLastOverdueSettleDt],
		[wLastSettleDt]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	SET ANSI_PADDING ON

	GO
	/****** Object:  Index [mAgentExt_idx02]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE NONCLUSTERED INDEX [mAgentExt_idx02] ON [dbo].[mAgentExt]
	(
		[wAgentCodeIn] ASC
	)
	INCLUDE ( 	[wCreditBlackList],
		[wLabelCashSecretPlay],
		[wLabelCreditSecretPlay],
		[wLabelIsFreeMargin],
		[wSmallAmount],
		[wStopM],
		[wStopSettleTran]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	SET ANSI_PADDING ON

	GO
	/****** Object:  Index [mAgentLevel_idx]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE NONCLUSTERED INDEX [mAgentLevel_idx] ON [dbo].[mAgentLevel]
	(
		[wLvlAgentCodeIn] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	SET ANSI_PADDING ON

	GO
	/****** Object:  Index [PI_mAgentLevel01]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE NONCLUSTERED INDEX [PI_mAgentLevel01] ON [dbo].[mAgentLevel]
	(
		[wEffectYearMth] ASC,
		[wExpireYearMth] ASC
	)
	INCLUDE ( 	[wAgentCodeIn],
		[wAgentLevel],
		[wLvlAgentCodeIn],
		[wShareLevel]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	SET ANSI_PADDING ON

	GO
	/****** Object:  Index [PI_mAgentLevel02]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE NONCLUSTERED INDEX [PI_mAgentLevel02] ON [dbo].[mAgentLevel]
	(
		[wIsShareGrp] ASC,
		[wEffectYearMth] ASC,
		[wExpireYearMth] ASC
	)
	INCLUDE ( 	[wAgentCodeIn],
		[wShareLevel]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	SET ANSI_PADDING ON

	GO
	/****** Object:  Index [PK_Agent]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE NONCLUSTERED INDEX [PK_Agent] ON [dbo].[mAgentLevel]
	(
		[wAgentCodeIn] ASC,
		[wLvlAgentCodeIn] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	SET ANSI_PADDING ON

	GO
	/****** Object:  Index [PK_Agent_Level]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE NONCLUSTERED INDEX [PK_Agent_Level] ON [dbo].[mAgentLevel]
	(
		[wEffectYearMth] ASC,
		[wExpireYearMth] ASC
	)
	INCLUDE ( 	[wAgentCodeIn],
		[wLvlAgentCodeIn]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	SET ANSI_PADDING ON

	GO
	/****** Object:  Index [PI_mCompanyLineGrp01]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE NONCLUSTERED INDEX [PI_mCompanyLineGrp01] ON [dbo].[mCompanyLineGrp]
	(
		[wLineGrp] ASC,
		[wCompNo] ASC,
		[wCageCodeIn] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	SET ANSI_PADDING ON

	GO
	/****** Object:  Index [IX_mSettlePeriod_wStartDate_RowID_wCompNo_wPeriodCodeIn_wYear_wMonth_wPeriod_wEndDate_wUpdBy_wUpdDt]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE NONCLUSTERED INDEX [IX_mSettlePeriod_wStartDate_RowID_wCompNo_wPeriodCodeIn_wYear_wMonth_wPeriod_wEndDate_wUpdBy_wUpdDt] ON [dbo].[mSettlePeriod]
	(
		[wStartDate] ASC
	)
	INCLUDE ( 	[RowID],
		[wCompNo],
		[wPeriodCodeIn],
		[wYear],
		[wMonth],
		[wPeriod],
		[wEndDate],
		[wUpdBy],
		[wUpdDt]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	/****** Object:  Index [PI_mSettlePeriod01]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE NONCLUSTERED INDEX [PI_mSettlePeriod01] ON [dbo].[mSettlePeriod]
	(
		[wCompNo] ASC,
		[wStartDate] ASC,
		[wEndDate] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	/****** Object:  Index [PI_mSettlePeriod02]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE NONCLUSTERED INDEX [PI_mSettlePeriod02] ON [dbo].[mSettlePeriod]
	(
		[wCompNo] ASC,
		[wStartDateTime] ASC,
		[wEndDateTime] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	SET ANSI_PADDING ON

	GO
	/****** Object:  Index [PK_Period]    Script Date: 20/7/2017 9:45:51 ******/
	CREATE NONCLUSTERED INDEX [PK_Period] ON [dbo].[mSettlePeriod]
	(
		[wCompNo] ASC,
		[wPeriodCodeIn] ASC,
		[wYear] ASC,
		[wMonth] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	GO
	EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'A-Active, T-Terminate, I-InActive' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'mAgent', @level2type=N'COLUMN',@level2name=N'wStatus'
	GO
	EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'AUTH,BOSS,STAFF' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'mAgent', @level2type=N'COLUMN',@level2name=N'wAuthIdentity'
	GO
	EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'[1] - Have Counter, 
	[-1] - No Counter but need to login and check agent info, 
	[0] - No Counter And no need to login [use to copy ¦þª÷³]©wSetting],
	[-2] - No Counter but belong to other line group' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'mCompanyLineGrp', @level2type=N'COLUMN',@level2name=N'wHaveCounter'
	GO
*/



/***** Cancel below script (no use) *****************************************************************************************************
---------------------------------------------------------------------------------------------
-- Step 2: Insert into Temp agent Record
	--------------------------
	/** mAgent **/
	-- TRUNCATE TABLE util.LevelMove_mAgent 
	;With ctdTopRelate as (
		SELECT wAgentCodeIn, wAgentCode_Old, wAgentCode, wCName 
		FROM magent 
		WHERE wType='agent' AND wStatus != 'T'
			AND wAgentCode_Old IN (
						'EB1', 
						'EE1',
						'XX1','XX2','XX3','XX4','XX5','XX6','XX7','XX8','XX9','XX12',
						'JJ1','JJ2','JJ3','JJ5',
						'EEO1',
						'JJS1',
						'XXXO1',
						'ZZ1','ZZ2','ZZ3','ZZ4','ZZ5','ZZ7','ZZ9',
						'ZZS1',
						'XBD1',
						'EO1','EO2','EO3','EO4','EO5','EO8')
	)
	-- INSERT INTO util.LevelMove_mAgent 
	SELECT a.*, v.wLvlAgentCodeIn AS wAgentCodeIn_CompRelate 
		FROM ctdTopRelate tr
		INNER JOIN dbo.mAgentLevel v ON v.wLvlAgentCodeIn=tr.wAgentCodeIn AND v.wExpireYearMth=''
		INNER JOIN dbo.mAgent a ON a.wAgentCodeIn=v.wAgentCodeIn
	--WHERE a.wStatus !='T'	-- Remark when run live data

	--------------------------
	/** mAgentLevel **/	
	-- TRUNCATE TABLE util.LevelMove_mAgentLevel 
	--INSERT INTO util.LevelMove_mAgentLevel
	SELECT v.* 
	FROM mAgentLevel v
		INNER JOIN util.LevelMove_mAgent a ON a.wAgentCodeIn=v.wAgentCodeIn
	WHERE v.wExpireYearMth='' 

	--------------------------
	/** eSettleItemSetLevel **/	
	-- TRUNCATE TABLE util.LevelMove_eSettleItemSetLevel 
	--INSERT INTO util.LevelMove_eSettleItemSetLevel
	SELECT v.* 
	FROM eSettleItemSetLevel v
		INNER JOIN util.LevelMove_mAgent a ON a.wAgentCodeIn=v.wAgentCodeIn
	WHERE v.wExpireYearMth='' 

	--------------------------
	/** eSettleItemSet **/	
	-- TRUNCATE TABLE util.LevelMove_mAgent 
	--INSERT INTO util.LevelMove_eSettleItemset
	SELECT v.* 
	FROM eSettleItemSet v
		INNER JOIN util.LevelMove_mAgent a ON a.wAgentCodeIn=v.wAgentCodeIn
	WHERE v.wExpireYearMth='' 
*/