CREATE TABLE [dbo].[mAgentExt] (
    [wAgentCodeIn]             VARCHAR (14)    NOT NULL,
    [wOutsideCreditRemark]     NVARCHAR (100)  NULL,
    [wIntroducerCredit]        NVARCHAR (20)   NULL,
    [wStopM]                   CHAR (1)        CONSTRAINT [DF__mAgentExt__wStop__6AF3D90B] DEFAULT ('N') NOT NULL,
    [wStopMRecoverCount]       INT             CONSTRAINT [DF__mAgentExt__wStop__6BE7FD44] DEFAULT ((0)) NOT NULL,
    [wStopSettleTran]          CHAR (1)        CONSTRAINT [DF__mAgentExt__wStop__6CDC217D] DEFAULT ('N') NOT NULL,
    [wCreditBlackList]         CHAR (1)        CONSTRAINT [DF__mAgentExt__wCred__6DD045B6] DEFAULT ('N') NOT NULL,
    [wLastSettleDt]            DATETIME2 (7)   NULL,
    [wLastOverdueSettleDt]     DATETIME2 (7)   NULL,
    [wExpCreditAmt]            NUMERIC (18, 4) CONSTRAINT [DF_mAgentExt_wChip_Win] DEFAULT ((0)) NULL,
    [wStopExp]                 CHAR (1)        CONSTRAINT [DF_mAgentExt_wStopExp] DEFAULT ('N') NOT NULL,
    [wExpAutoPay]              CHAR (1)        CONSTRAINT [DF_mAgentExt_wExpAutoPay] DEFAULT ('N') NOT NULL,
    [wMarketLevelType]         VARCHAR (20)    CONSTRAINT [DF_mAgentExt_wExpAutoPay1] DEFAULT ('EMPTY') NOT NULL,
    [wAccAppFormData]          NVARCHAR (MAX)  NULL,
    [wAccAppFormSignRID]       BIGINT          NULL,
    [wSmallAmount]             CHAR (1)        CONSTRAINT [DF_mAgentExt_wSmallAmount] DEFAULT ('N') NOT NULL,
    [wRollSMSUnderAgent]       CHAR (1)        CONSTRAINT [DF_mAgentExt_wRollSMSUnderAgent] DEFAULT ('N') NOT NULL,
    [wDownloadSunCityApp]      CHAR (1)        CONSTRAINT [DF_mAgentExt_wDownloadSunCityApp] DEFAULT ('N') NOT NULL,
    [wSubscribeSunCity]        CHAR (1)        CONSTRAINT [DF_mAgentExt_wSubscribeSunCity] DEFAULT ('N') NOT NULL,
    [wIntroSunChat]            CHAR (1)        CONSTRAINT [DF_mAgentExt_wIntroSunChat] DEFAULT ('N') NOT NULL,
    [wDoNotDistrubList]        CHAR (1)        CONSTRAINT [DF_mAgentExt_wDoNotDistrubList] DEFAULT ('N') NOT NULL,
    [wCardValidFrom]           DATETIME2 (7)   NULL,
    [wFirstChoiceMessage]      VARCHAR (36)    CONSTRAINT [DF_mAgentExt_wFirstChoiceMessage] DEFAULT ('0') NOT NULL,
    [wMembershipClubRemark]    NVARCHAR (300)  CONSTRAINT [DF_mAgentExt_wMembershipClubRemark] DEFAULT ('') NOT NULL,
    [wInternalUse]             CHAR (1)        CONSTRAINT [DF_mAgentExt_wInternalUse] DEFAULT ('N') NOT NULL,
    [wPlaceOfIssue]            VARCHAR (3)     CONSTRAINT [DF_mAgentExt_wPlaceOfIssue] DEFAULT ('') NOT NULL,
    [wBindingSunAppTel]        NVARCHAR (300)  CONSTRAINT [DF_mAgentExt_wBindingSunAppTel] DEFAULT ('') NOT NULL,
    [wUpdBy]                   BIGINT          NOT NULL,
    [wUpdDt]                   DATETIME2 (7)   CONSTRAINT [DF__mAgentExt__wUpdD__7A361C9B] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wIsSupremacy]             CHAR (1)        CONSTRAINT [DF_mAgentExt_IsSupremacy] DEFAULT ('N') NOT NULL,
    [wStoreOutPeriodLimit]     CHAR (1)        CONSTRAINT [DF_mAgentExt_wStoreOutPeriodLimit] DEFAULT ('N') NOT NULL,
    [wStoreOutPeriodLimitAmt]  NUMERIC (18, 4) CONSTRAINT [DF_mAgentExt_wStoreOutPeriodLimitAmt] DEFAULT ((0)) NOT NULL,
    [wStoreOutOneTimeLimit]    CHAR (1)        CONSTRAINT [DF_mAgentExt_wStoreOutOneTimeLimit] DEFAULT ('N') NOT NULL,
    [wStoreOutOneTimeLimitAmt] NUMERIC (18, 4) CONSTRAINT [DF_mAgentExt_wStoreOutOneTimeLimitAmt] DEFAULT ((0)) NOT NULL,
    [wIsManualAgentType]       CHAR (1)        CONSTRAINT [DF_mAgentExt_wIsManualAgentType] DEFAULT ('') NOT NULL,
    [wIsPatron]                CHAR (1)        CONSTRAINT [DF_mAgentExt_wIsPatron] DEFAULT ('') NOT NULL,
    [wIsMDCount]               CHAR (1)        CONSTRAINT [DF_mAgentExt_wIsMDCount] DEFAULT ('N') NOT NULL,
    [wMDAdjust]                NUMERIC (12, 6) CONSTRAINT [DF_mAgentExt_wMDAdjust] DEFAULT ((100)) NOT NULL,
    [wIsNewsSubscripted]       CHAR (1)        CONSTRAINT [DF_mAgentExt_wIsNewsSubscripted] DEFAULT ('N') NOT NULL,
    [wIsIntroSunChat]          CHAR (1)        CONSTRAINT [DF_mAgentExt_wIsIntroSunChar] DEFAULT ('N') NOT NULL,
    [wIsOnDontDisturbList]     CHAR (1)        CONSTRAINT [DF_mAgentExt_wIsOnDontDisturbList] DEFAULT ('N') NOT NULL,
    [wAgentTypeRemark]         NVARCHAR (500)  CONSTRAINT [DF_mAgentExt_wAgentType] DEFAULT ('') NOT NULL,
    [wExtGrpProfitRate]        NUMERIC (12, 6) CONSTRAINT [DF_mAgentExt_wExtGrpProfitRate] DEFAULT ('0') NOT NULL,
    [wIsExtGrp]                CHAR (1)        CONSTRAINT [DF_mAgentExt_wIsExtGrp] DEFAULT ('N') NOT NULL,
    [wLabelCashSecretPlay]     CHAR (1)        CONSTRAINT [DF_mAgentExt_wLabelCashSecretPlay] DEFAULT ('N') NOT NULL,
    [wLabelCreditSecretPlay]   CHAR (1)        CONSTRAINT [DF_mAgentExt_wLabelCreditSecretPlay] DEFAULT ('N') NOT NULL,
    [wLabelIsFreeMargin]       CHAR (1)        CONSTRAINT [DF_mAgentExt_wLabelIsFreeMargin] DEFAULT ('N') NOT NULL,
    CONSTRAINT [PK__mAgentEx__A23A7F57CEABF2AD] PRIMARY KEY CLUSTERED ([wAgentCodeIn] ASC) ON [PRIMARY]
) TEXTIMAGE_ON [PRIMARY];





































GO



GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Update in SetCreditControlAssess', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wStopM';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'最後還款日期', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wLastSettleDt';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'最後還已過期貸款日期', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wLastOverdueSettleDt';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'存卡 WIN總數', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wExpCreditAmt';


GO

GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'小額 戶口類型一種 只可批小額Marker 在查數易顯示用', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wSmallAmount';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM戶口會藉部相關資料管理 - 自動轉帳授權書/消費批額管理 - 消費自動轉帳: [Y]es or [N]o (Default: N)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wExpAutoPay';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM戶口會藉部相關資料管理 - 關注太陽城訂閱號: [Y]es or [N]o (Default: N)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wSubscribeSunCity';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'復M 次數', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wStopMRecoverCount';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N' CRM戶口會藉部相關資料管理 - 會藉部備註', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wMembershipClubRemark';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM戶口會藉部相關資料管理 - 介紹SUN CHAT: [Y]es or [N]o (Default: N)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wIntroSunChat';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'內部使用', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wInternalUse';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM戶口會藉部相關資料管理 - 首選收訊息方式 wCode from mCRMLookUp where wType=''MESSAGEMETHOD'' ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wFirstChoiceMessage';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM戶口會藉部相關資料管理 - 下載太陽城APP: [Y]es or [N]o (Default: N)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wDownloadSunCityApp';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM戶口會藉部相關資料管理 - 不打擾名單: [Y]es or [N]o (Default: N)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wDoNotDistrubList';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'CRM戶口會藉部相關資料管理 - 換卡日期', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wCardValidFrom';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'簽發地點', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wPlaceOfIssue';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'至尊（由華哥指定之重要人士身份，不必和業績掛鉤，此身份需要系統設定一個人手輸入功能，權限暫定開放給 高級副總裁 Maureen / 業務發展部副總監 Kit / 業務發展部助理副總監 Vincent / 業務發展部策劃高級經理 Rick 輸入）', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wIsSupremacy';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'綁定太陽城app電話', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wBindingSunAppTel';


GO
CREATE NONCLUSTERED INDEX [mAgentExt_idx]
    ON [dbo].[mAgentExt]([wAgentCodeIn] ASC)
    INCLUDE([wLastSettleDt], [wLastOverdueSettleDt]);


GO
CREATE TRIGGER [dbo].[trmAgentExtLog] ON dbo.mAgentExt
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
							,[wIntroSunChat],[wDoNotDistrubList],[wCardValidFrom],[wFirstChoiceMessage],[wMembershipClubRemark],[wInternalUse],[wPlaceOfIssue],[wBindingSunAppTel]
							,[wUpdBy],[wUpdDt],[wIsSupremacy],[wStoreOutPeriodLimit],[wStoreOutPeriodLimitAmt],[wStoreOutOneTimeLimit],[wStoreOutOneTimeLimitAmt],[wIsManualAgentType]
							,[wIsPatron], [wIsMDCount], [wMDAdjust],[wIsNewsSubscripted],[wIsIntroSunChat],[wIsOnDontDisturbList],[wAgentTypeRemark]
							,[wExtGrpProfitRate],[wIsExtGrp],[wLabelCashSecretPlay],[wLabelCreditSecretPlay],[wLabelIsFreeMargin]
						FROM inserted WHERE wAgentCodeIn = @sAgentCodeIn FOR XML AUTO)

				SET @sContentOld =
					(SELECT [wAgentCodeIn],[wOutsideCreditRemark],[wIntroducerCredit],[wStopM],[wStopMRecoverCount],[wStopSettleTran],[wCreditBlackList],[wLastSettleDt],[wLastOverdueSettleDt]
							,[wExpCreditAmt],[wStopExp],[wExpAutoPay],[wMarketLevelType],[wAccAppFormSignRID],[wSmallAmount],[wRollSMSUnderAgent],[wDownloadSunCityApp],[wSubscribeSunCity]
							,[wIntroSunChat],[wDoNotDistrubList],[wCardValidFrom],[wFirstChoiceMessage],[wMembershipClubRemark],[wInternalUse],[wPlaceOfIssue],[wBindingSunAppTel]
							,[wUpdBy],[wUpdDt],[wIsSupremacy],[wStoreOutPeriodLimit],[wStoreOutPeriodLimitAmt],[wStoreOutOneTimeLimit],[wStoreOutOneTimeLimitAmt],[wIsManualAgentType]
							,[wIsPatron], [wIsMDCount], [wMDAdjust],[wIsNewsSubscripted],[wIsIntroSunChat],[wIsOnDontDisturbList],[wAgentTypeRemark]
							,[wExtGrpProfitRate],[wIsExtGrp],[wLabelCashSecretPlay],[wLabelCreditSecretPlay],[wLabelIsFreeMargin]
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
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'期限可動用金額 - systable 設,一定日數內轉出金額超過需要獨立權限 (回M 不計算) (港幣)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wStoreOutPeriodLimitAmt';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'單次可動用金額 單次轉出金額超過需要獨立權限 (回M 不計算) (港幣)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wStoreOutOneTimeLimitAmt';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'is use mAgent.wAgentType', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wIsManualAgentType';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'人頭戶', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wIsPatron';


GO
CREATE NONCLUSTERED INDEX [mAgentExt_idx02]
    ON [dbo].[mAgentExt]([wAgentCodeIn] ASC)
    INCLUDE([wCreditBlackList], [wLabelCashSecretPlay], [wLabelCreditSecretPlay], [wLabelIsFreeMargin], [wSmallAmount], [wStopM], [wStopSettleTran])
    ON [PRIMARY];


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'免下線保證金 Y = 股東及下線 免保證金LABEL ON', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wLabelIsFreeMargin';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'批額偷食 Y = 下線偷食批額LABEL ON', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wLabelCreditSecretPlay';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'現金偷食 Y = 下線偷食現金LABEL ON', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wLabelCashSecretPlay';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'不打擾名單', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wIsOnDontDisturbList';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'關注太陽城訂閱號', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wIsNewsSubscripted';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'介紹SUN CHAT', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wIsIntroSunChat';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Y = 外團', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wIsExtGrp';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'外團佔成 (100 - wExtGrpProfitRate = 公司佔成)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wExtGrpProfitRate';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'remark agent type change reason', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgentExt', @level2type = N'COLUMN', @level2name = N'wAgentTypeRemark';

