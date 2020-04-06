CREATE TABLE [dbo].[mAgentExt]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wOutsideCreditRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIntroducerCredit] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStopM] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wStop__6AF3D90B] DEFAULT ('N'),
[wStopMRecoverCount] [int] NOT NULL CONSTRAINT [DF__mAgentExt__wStop__6BE7FD44] DEFAULT ((0)),
[wStopSettleTran] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wStop__6CDC217D] DEFAULT ('N'),
[wCreditBlackList] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wCred__6DD045B6] DEFAULT ('N'),
[wLastSettleDt] [datetime2] NULL,
[wLastOverdueSettleDt] [datetime2] NULL,
[wExpCreditAmt] [numeric] (18, 4) NULL CONSTRAINT [DF_mAgentExt_wChip_Win] DEFAULT ((0)),
[wStopExp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wStopExp] DEFAULT ('N'),
[wExpAutoPay] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wExpAutoPay] DEFAULT ('N'),
[wMarketLevelType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wExpAutoPay1] DEFAULT ('EMPTY'),
[wAccAppFormData] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAccAppFormSignRID] [bigint] NULL,
[wSmallAmount] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wSmallAmount] DEFAULT ('N'),
[wRollSMSUnderAgent] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wRollSMSUnderAgent] DEFAULT ('N'),
[wDownloadSunCityApp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wDownloadSunCityApp] DEFAULT ('N'),
[wSubscribeSunCity] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wSubscribeSunCity] DEFAULT ('N'),
[wIntroSunChat] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wIntroSunChat] DEFAULT ('N'),
[wDoNotDistrubList] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wDoNotDistrubList] DEFAULT ('N'),
[wCardValidFrom] [datetime2] NULL,
[wFirstChoiceMessage] [varchar] (36) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wFirstChoiceMessage] DEFAULT ('0'),
[wMembershipClubRemark] [nvarchar] (300) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wMembershipClubRemark] DEFAULT (''),
[wInternalUse] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wInternalUse] DEFAULT ('N'),
[wPlaceOfIssue] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wPlaceOfIssue] DEFAULT (''),
[wBindingSunAppTel] [nvarchar] (300) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wBindingSunAppTel] DEFAULT (''),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mAgentExt__wUpdD__7A361C9B] DEFAULT ([dbo].[fnUTC8Now]()),
[wIsSupremacy] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_IsSupremacy] DEFAULT ('N'),
[wStoreOutPeriodLimit] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wStoreOutPeriodLimit] DEFAULT ('N'),
[wStoreOutPeriodLimitAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_mAgentExt_wStoreOutPeriodLimitAmt] DEFAULT ((0)),
[wStoreOutOneTimeLimit] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wStoreOutOneTimeLimit] DEFAULT ('N'),
[wStoreOutOneTimeLimitAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_mAgentExt_wStoreOutOneTimeLimitAmt] DEFAULT ((0)),
[wIsManualAgentType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wIsManualAgentType] DEFAULT (''),
[wIsPatron] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wIsPatron] DEFAULT (''),
[wIsMDCount] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wIsMDCount] DEFAULT ('N'),
[wMDAdjust] [numeric] (12, 6) NOT NULL CONSTRAINT [DF_mAgentExt_wMDAdjust] DEFAULT ((100)),
[wIsNewsSubscripted] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wIsNewsSubscripted] DEFAULT ('N'),
[wIsIntroSunChat] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wIsIntroSunChar] DEFAULT ('N'),
[wIsOnDontDisturbList] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wIsOnDontDisturbList] DEFAULT ('N'),
[wAgentTypeRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wAgentType] DEFAULT (''),
[wExtGrpProfitRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF_mAgentExt_wExtGrpProfitRate] DEFAULT ('0'),
[wIsExtGrp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wIsExtGrp] DEFAULT ('N'),
[wLabelCashSecretPlay] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wLabelCashSecretPlay] DEFAULT ('N'),
[wLabelCreditSecretPlay] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wLabelCreditSecretPlay] DEFAULT ('N'),
[wLabelIsFreeMargin] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wLabelIsFreeMargin] DEFAULT ('N'),
[wIsFamous] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wIsFa__29D1B7D2] DEFAULT ('N'),
[wSunAppTransferLimit] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mAgentExt__wSunA__2AC5DC0B] DEFAULT ((200000)),
[wIsSpecApprovedCredit] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wIsSp__73409CF7] DEFAULT ('N'),
[wProvinceCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wProvinceCode] DEFAULT (''),
[wCityCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wCityCode] DEFAULT (''),
[wCountyCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wCountyCode] DEFAULT (''),
[wStreetCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wStreetCode] DEFAULT (''),
[wIsCompRelate] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wIsCompRelate] DEFAULT (''),
[wAgentCodeIn_CompRelate] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mAgentExt__wAgen__508C5D97] DEFAULT (''),
[wStatusRecoverCount] [int] NULL,
[wFollowByUsrID] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wFollowByUsrID] DEFAULT (''),
[wAuRemark] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAuRemarkValue] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsSpecialCreateAcct] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wIsSpecialCreateAcct] DEFAULT ('N'),
[wSpecialCreateDept] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wSpecialCreateDept] DEFAULT (''),
[wSpecialCreateContent] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wSpecialCreateContent] DEFAULT (''),
[wIsSpecialCreateQualified] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wIsSpecialCreateQualified] DEFAULT ('I'),
[wOtherLineGrpStoreNegative] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mAgentExt_wOtherLineGrpStoreNegative] DEFAULT ('N'),
[wOtherLineGrpStoreNegativeAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_mAgentExt_wOtherLineGrpStoreNegativeAmt] DEFAULT ((0))
) ON [PRIMARY]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treAgentExt_Label] ON [dbo].[mAgentExt]
WITH EXECUTE AS CALLER
AFTER INSERT, UPDATE, DELETE
AS 
BEGIN
	SET NOCOUNT ON;
	DECLARE @sContext_info varbinary(128) = CONTEXT_INFO()

	IF @sContext_info is null or cast(@sContext_info as varchar(128)) <> N'skipTableLog' BEGIN
		DECLARE @sAgentCodeIn	VARCHAR(14),
				@sRowID         BIGINT,
				@sUpdBy         BIGINT = 0,
				@sCompNo        INT = 10,
				@sSpParam	    VARCHAR(2000)

		-- Insert statements for trigger here
		SELECT 
		@sAgentCodeIn = i.wAgentCodeIn,
		@sCompNo = ma.wCompNo,
		@sUpdBy = i.wUpdBy
		FROM Inserted i
		INNER JOIN RollsMary.dbo.mAgent ma
		ON i.wAgentCodeIn = ma.wAgentCodeIn


		IF @sAgentCodeIn <> '' BEGIN
			SET @sSpParam = '@pAgentCodeIn = '''+ @sAgentCodeIn +'''' +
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
			    'SETAGENTLABEL_AGENTEXTDATA',            -- wProcsType - varchar(50)
			    'SUNERP.util.SetAgentLabel_AGENTEXTDATA',            -- wSpName - varchar(50)
			    @sSpParam,           -- wSpParam - nvarchar(max)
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
CREATE TRIGGER [dbo].[trmAgentExtLog] ON [dbo].[mAgentExt]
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
        	SELECT wAgentCodeIn FROM inserted
            UNION
            SELECT wAgentCodeIn FROM deleted WHERE @sEventType  = 'd'
        OPEN curData
        FETCH NEXT FROM curData INTO @sAgentCodeIn
        WHILE (@@FETCH_STATUS = 0) BEGIN

			IF (@sEventType = 'i')
				SET @sContentNew = (SELECT * FROM inserted WHERE wAgentCodeIn = @sAgentCodeIn FOR XML AUTO)
			
        	IF (@sEventType = 'u') BEGIN
	        	SET @sContentNew = 
					(SELECT [wAgentCodeIn],[wOutsideCreditRemark],[wIntroducerCredit],[wStopM],[wStopMRecoverCount],[wStopSettleTran],[wCreditBlackList],[wLastSettleDt],[wLastOverdueSettleDt]
							,[wExpCreditAmt],[wStopExp],[wExpAutoPay],[wMarketLevelType],[wAccAppFormSignRID],[wSmallAmount],[wRollSMSUnderAgent],[wDownloadSunCityApp],[wSubscribeSunCity]
							,[wIntroSunChat],[wDoNotDistrubList],[wCardValidFrom],[wFirstChoiceMessage],[wMembershipClubRemark],[wInternalUse],[wBindingSunAppTel]
							,[wUpdBy],[wUpdDt],[wIsSupremacy],[wStoreOutPeriodLimit],[wStoreOutPeriodLimitAmt],[wStoreOutOneTimeLimit],[wStoreOutOneTimeLimitAmt],[wIsManualAgentType]
							,[wIsPatron], [wIsMDCount], [wMDAdjust],[wIsNewsSubscripted],[wIsIntroSunChat],[wIsOnDontDisturbList],[wAgentTypeRemark]
							,[wExtGrpProfitRate],[wIsExtGrp],[wLabelCashSecretPlay],[wLabelCreditSecretPlay],[wLabelIsFreeMargin],[wSunAppTransferLimit],[wIsFamous],[wPlaceOfIssue]
							,[wProvinceCode],[wCityCode],[wCountyCode],[wStreetCode],[wIsCompRelate],[wAgentCodeIn_CompRelate],[wFollowByUsrID],[wIsSpecialCreateAcct],[wIsSpecialCreateQualified]
						FROM inserted WHERE wAgentCodeIn = @sAgentCodeIn FOR XML AUTO)

				SET @sContentOld =
					(SELECT [wAgentCodeIn],[wOutsideCreditRemark],[wIntroducerCredit],[wStopM],[wStopMRecoverCount],[wStopSettleTran],[wCreditBlackList],[wLastSettleDt],[wLastOverdueSettleDt]
							,[wExpCreditAmt],[wStopExp],[wExpAutoPay],[wMarketLevelType],[wAccAppFormSignRID],[wSmallAmount],[wRollSMSUnderAgent],[wDownloadSunCityApp],[wSubscribeSunCity]
							,[wIntroSunChat],[wDoNotDistrubList],[wCardValidFrom],[wFirstChoiceMessage],[wMembershipClubRemark],[wInternalUse],[wBindingSunAppTel]
							,[wUpdBy],[wUpdDt],[wIsSupremacy],[wStoreOutPeriodLimit],[wStoreOutPeriodLimitAmt],[wStoreOutOneTimeLimit],[wStoreOutOneTimeLimitAmt],[wIsManualAgentType]
							,[wIsPatron], [wIsMDCount], [wMDAdjust],[wIsNewsSubscripted],[wIsIntroSunChat],[wIsOnDontDisturbList],[wAgentTypeRemark]
							,[wExtGrpProfitRate],[wIsExtGrp],[wLabelCashSecretPlay],[wLabelCreditSecretPlay],[wLabelIsFreeMargin],[wSunAppTransferLimit],[wIsFamous],[wPlaceOfIssue]
							,[wProvinceCode],[wCityCode],[wCountyCode],[wStreetCode],[wIsCompRelate],[wAgentCodeIn_CompRelate],[wFollowByUsrID],[wIsSpecialCreateAcct],[wIsSpecialCreateQualified]
						FROM deleted WHERE wAgentCodeIn = @sAgentCodeIn FOR XML AUTO)			
			END

            IF (@sEventType = 'd')
	            SET @sContentOld = (SELECT * FROM deleted WHERE wAgentCodeIn = @sAgentCodeIn FOR XML AUTO)			

     EXEC spa.WriteTableLog @sCompNo, null, @sAgentCodeIn, null, @sTableName, @sContentOld, @sContentNew, @sEventType, null, @sNow
	        
            FETCH NEXT FROM curData INTO @sAgentCodeIn
       END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
ALTER TABLE [dbo].[mAgentExt] ADD CONSTRAINT [PK__mAgentEx__A23A7F57CEABF2AD] PRIMARY KEY CLUSTERED  ([wAgentCodeIn]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [mAgentExt_idx] ON [dbo].[mAgentExt] ([wAgentCodeIn]) INCLUDE ([wLastOverdueSettleDt], [wLastSettleDt]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [mAgentExt_idx02] ON [dbo].[mAgentExt] ([wAgentCodeIn]) INCLUDE ([wCreditBlackList], [wLabelCashSecretPlay], [wLabelCreditSecretPlay], [wLabelIsFreeMargin], [wSmallAmount], [wStopM], [wStopSettleTran]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'remark agent type change reason', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wAgentTypeRemark'
GO
EXEC sp_addextendedproperty N'MS_Description', N'綁定太陽城app電話', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wBindingSunAppTel'
GO
EXEC sp_addextendedproperty N'MS_Description', N'CRM戶口會藉部相關資料管理 - 換卡日期', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wCardValidFrom'
GO
EXEC sp_addextendedproperty N'MS_Description', N'城市', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wCityCode'
GO
EXEC sp_addextendedproperty N'MS_Description', N'縣區', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wCountyCode'
GO
EXEC sp_addextendedproperty N'MS_Description', N'CRM戶口會藉部相關資料管理 - 不打擾名單: [Y]es or [N]o (Default: N)', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wDoNotDistrubList'
GO
EXEC sp_addextendedproperty N'MS_Description', N'CRM戶口會藉部相關資料管理 - 下載太陽城APP: [Y]es or [N]o (Default: N)', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wDownloadSunCityApp'
GO
EXEC sp_addextendedproperty N'MS_Description', N'CRM戶口會藉部相關資料管理 - 自動轉帳授權書/消費批額管理 - 消費自動轉帳: [Y]es or [N]o (Default: N)', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wExpAutoPay'
GO
EXEC sp_addextendedproperty N'MS_Description', N'存卡 WIN總數', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wExpCreditAmt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'外團佔成 (100 - wExtGrpProfitRate = 公司佔成)', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wExtGrpProfitRate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'CRM戶口會藉部相關資料管理 - 首選收訊息方式 wCode from mCRMLookUp where wType=''MESSAGEMETHOD'' ', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wFirstChoiceMessage'
GO
EXEC sp_addextendedproperty N'MS_Description', N'內部使用', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wInternalUse'
GO
EXEC sp_addextendedproperty N'MS_Description', N'CRM戶口會藉部相關資料管理 - 介紹SUN CHAT: [Y]es or [N]o (Default: N)', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wIntroSunChat'
GO
EXEC sp_addextendedproperty N'MS_Description', N'empty - not comp relate, Y - comp relate, N- not comp relate, if wAgentCodeIn_CompRelate have value (get from compno=0 [default])', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wIsCompRelate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Y = 外團', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wIsExtGrp'
GO
EXEC sp_addextendedproperty N'MS_Description', N'名人戶口', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wIsFamous'
GO
EXEC sp_addextendedproperty N'MS_Description', N'介紹SUN CHAT', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wIsIntroSunChat'
GO
EXEC sp_addextendedproperty N'MS_Description', N'is use mAgent.wAgentType', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wIsManualAgentType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'關注太陽城訂閱號', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wIsNewsSubscripted'
GO
EXEC sp_addextendedproperty N'MS_Description', N'不打擾名單', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wIsOnDontDisturbList'
GO
EXEC sp_addextendedproperty N'MS_Description', N'人頭戶', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wIsPatron'
GO
EXEC sp_addextendedproperty N'MS_Description', N'至尊（由華哥指定之重要人士身份，不必和業績掛鉤，此身份需要系統設定一個人手輸入功能，權限暫定開放給 高級副總裁 Maureen / 業務發展部副總監 Kit / 業務發展部助理副總監 Vincent / 業務發展部策劃高級經理 Rick 輸入）', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wIsSupremacy'
GO
EXEC sp_addextendedproperty N'MS_Description', N'現金偷食 Y = 下線偷食現金LABEL ON', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wLabelCashSecretPlay'
GO
EXEC sp_addextendedproperty N'MS_Description', N'批額偷食 Y = 下線偷食批額LABEL ON', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wLabelCreditSecretPlay'
GO
EXEC sp_addextendedproperty N'MS_Description', N'免下線保證金 Y = 股東及下線 免保證金LABEL ON', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wLabelIsFreeMargin'
GO
EXEC sp_addextendedproperty N'MS_Description', N'最後還已過期貸款日期', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wLastOverdueSettleDt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'最後還款日期', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wLastSettleDt'
GO
EXEC sp_addextendedproperty N'MS_Description', N' CRM戶口會藉部相關資料管理 - 會藉部備註', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wMembershipClubRemark'
GO
EXEC sp_addextendedproperty N'MS_Description', N'簽發地點', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wPlaceOfIssue'
GO
EXEC sp_addextendedproperty N'MS_Description', N'省份', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wProvinceCode'
GO
EXEC sp_addextendedproperty N'MS_Description', N'小額 戶口類型一種 只可批小額Marker 在查數易顯示用', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wSmallAmount'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Update in SetCreditControlAssess', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wStopM'
GO
EXEC sp_addextendedproperty N'MS_Description', N'復M 次數', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wStopMRecoverCount'
GO
EXEC sp_addextendedproperty N'MS_Description', N'單次可動用金額 單次轉出金額超過需要獨立權限 (回M 不計算) (港幣)', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wStoreOutOneTimeLimitAmt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'期限可動用金額 - systable 設,一定日數內轉出金額超過需要獨立權限 (回M 不計算) (港幣)', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wStoreOutPeriodLimitAmt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'街道', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wStreetCode'
GO
EXEC sp_addextendedproperty N'MS_Description', N'CRM戶口會藉部相關資料管理 - 關注太陽城訂閱號: [Y]es or [N]o (Default: N)', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wSubscribeSunCity'
GO
EXEC sp_addextendedproperty N'MS_Description', N'SUN APP 每日轉帳上限', 'SCHEMA', N'dbo', 'TABLE', N'mAgentExt', 'COLUMN', N'wSunAppTransferLimit'
GO
