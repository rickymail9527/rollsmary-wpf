	declare @sContext_info varbinary(128)
	SET @sContext_info = cast('skipTableLog' as varbinary(128))
	set Context_info @sContext_info


	CREATE TABLE [dbo].[mAgentExt_keepforCredit](
		[wAgentCodeIn]				[VARCHAR](14) NOT NULL,
		[wOutsideCreditRemark]		[NVARCHAR](100) NULL,
		[wIntroducerCredit]			[NVARCHAR](20) NULL,
		[wStopM]					[CHAR](1) NOT NULL DEFAULT ('N'),
		[wStopMRecoverCount]		[INT] NOT NULL DEFAULT ((0)),
		[wStopSettleTran]			[CHAR](1) NOT NULL  DEFAULT ('N'),
		[wCreditBlackList]			[CHAR](1) NOT NULL DEFAULT ('N'),
		[wLastSettleDt]				[DATETIME2](7) NULL,
		[wLastOverdueSettleDt]		[DATETIME2](7) NULL,
		[wExpCreditAmt]				[NUMERIC](18, 4) NULL  DEFAULT ((0)),
		[wStopExp]					[CHAR](1) NOT NULL  DEFAULT ('N'),
		[wExpAutoPay]				[CHAR](1) NOT NULL DEFAULT ('N'),
		[wMarketLevelType]			[VARCHAR](20) NOT NULL  DEFAULT ('EMPTY'),
		[wAccAppFormData]			[NVARCHAR](max) NULL,
		[wAccAppFormSignRID]		[BIGINT] NULL,
		[wSmallAmount]				[CHAR](1) NOT NULL DEFAULT ('N'),
		[wRollSMSUnderAgent]		[CHAR](1) NOT NULL  DEFAULT ('N'),
		[wDownloadSunCityApp]		[CHAR](1) NOT NULL DEFAULT ('N'),
		[wSubscribeSunCity]			[CHAR](1) NOT NULL  DEFAULT ('N'),
		[wIntroSunChat]				[CHAR](1) NOT NULL  DEFAULT ('N'),
		[wDoNotDistrubList]			[CHAR](1) NOT NULL  DEFAULT ('N'),
		[wCardValidFrom]			[DATETIME2](7) NULL,
		[wFirstChoiceMessage]		[varchar](36) NOT NULL DEFAULT ('0'),
		[wMembershipClubRemark]		[nvarchar](300) NOT NULL  DEFAULT (''),
		[wInternalUse]				[CHAR](1) NOT NULL  DEFAULT ('N'),
		[wPlaceOfIssue]				[VARCHAR](3) NOT NULL  DEFAULT (''),
		[wBindingSunAppTel]			[NVARCHAR](300) NOT NULL  DEFAULT (''),
		[wUpdBy]					[BIGINT] NOT NULL,
		[wUpdDt]					[DATETIME2](7) NOT NULL  DEFAULT ([dbo].[fnUTC8Now]()),
		[wIsSupremacy]				[CHAR](1) NOT NULL  DEFAULT ('N'),
	 CONSTRAINT [PK__mAgentExt_keepforCredit__A23A7F57CEABF2AD] PRIMARY KEY CLUSTERED 
	(
		[wAgentCodeIn] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]


	INSERT INTO mAgentExt_keepforCredit
	SELECT 
	[wAgentCodeIn]			
	,[wOutsideCreditRemark]	
	,[wIntroducerCredit]		
	,[wStopM]				
	,[wStopMRecoverCount]	
	,[wStopSettleTran]		
	,[wCreditBlackList]		
	,[wLastSettleDt]			
	,[wLastOverdueSettleDt]	
	,[wExpCreditAmt]			
	,[wStopExp]				
	,[wExpAutoPay]			
	,[wMarketLevelType]		
	,[wAccAppFormData]		
	,[wAccAppFormSignRID]	
	,[wSmallAmount]			
	,[wRollSMSUnderAgent]	
	,[wDownloadSunCityApp]	
	,[wSubscribeSunCity]		
	,[wIntroSunChat]			
	,[wDoNotDistrubList]		
	,[wCardValidFrom]		
	,[wFirstChoiceMessage]	
	,[wMembershipClubRemark]	
	,[wInternalUse]			
	,[wPlaceOfIssue]			
	,[wBindingSunAppTel]		
	,[wUpdBy]				
	,[wUpdDt]				
	,[wIsSupremacy]			
	FROM mAgentExt WHERE wStopM = 'Y'

	--SELECT * 
	Update mae set wStopM = 'N'
	FROM dbo.mAgentExt mae WHERE mae.wStopM = 'Y'

	;WITH cteStopMAC AS (
	SELECT wAgentCodeIn FROM dbo.eCreditTran ect WHERE ect.wStatus = 'O' AND ect.wURemark LIKE 'PAUSE'
	GROUP BY ect.wAgentCodeIn
	)

	--SELECT * 
	UPDATE mae SET mae.wStopM = 'Y'
	FROM cteStopMAC cc
	INNER JOIN dbo.mAgentExt mae
	ON cc.wAgentCodeIn = mae.wAgentCodeIn


