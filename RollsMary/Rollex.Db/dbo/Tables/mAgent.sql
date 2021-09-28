CREATE TABLE [dbo].[mAgent] (
    [RowID]                   BIGINT          NOT NULL,
    [wCompNo]                 INT             CONSTRAINT [DF__mAgent__wCompNo__1DB06A4F] DEFAULT ((0)) NOT NULL,
    [wCageCodeIn]             VARCHAR (14)    CONSTRAINT [DF__mAgent__wCageCod__1EA48E88] DEFAULT ('') NOT NULL,
    [wAgentCode]              NVARCHAR (20)   CONSTRAINT [DF__mAgent__wAgentCo__1F98B2C1] DEFAULT ('') NOT NULL,
    [wSubCode]                NVARCHAR (5)    CONSTRAINT [DF__mAgent__wSubCode__247D636F] DEFAULT ('') NULL,
    [wAgentCodeIn]            VARCHAR (14)    CONSTRAINT [DF__mAgent__wAgentCo__208CD6FA] DEFAULT ('') NOT NULL,
    [wCName]                  NVARCHAR (30)   CONSTRAINT [DF__mAgent__wCName__2180FB33] DEFAULT ('') NULL,
    [wEName]                  NVARCHAR (40)   CONSTRAINT [DF__mAgent__wEName__22751F6C] DEFAULT ('') NULL,
    [wNickName]               NVARCHAR (40)   CONSTRAINT [DF__mAgent__wNickNam__236943A5] DEFAULT ('') NULL,
    [wSex]                    CHAR (1)        CONSTRAINT [DF__mAgent__wSex__245D67DE] DEFAULT ('') NOT NULL,
    [wBirthDate]              DATE            NULL,
    [wAddress]                NVARCHAR (200)  CONSTRAINT [DF__mAgent__wAddress__257187A8] DEFAULT ('') NULL,
    [wTel]                    NVARCHAR (150)  CONSTRAINT [DF__mAgent__wTel__2645B050] DEFAULT ('') NULL,
    [wTelSMS]                 VARCHAR (200)   CONSTRAINT [DF__mAgent__wSMSTelN__2665ABE1] DEFAULT ('') NULL,
    [wTelSMS_Roll]            VARCHAR (200)   CONSTRAINT [DF__mAgent__wSMSTelN__2759D01A] DEFAULT ('') NULL,
    [wIDType]                 VARCHAR (50)    CONSTRAINT [DF__mAgent__wIDType__33BFA6FF] DEFAULT ('') NULL,
    [wIDNo]                   VARCHAR (50)    CONSTRAINT [DF__mAgent__wIDNo__2739D489] DEFAULT ('') NULL,
    [wNationality]            VARCHAR (3)     CONSTRAINT [DF__mAgent__wNationality] DEFAULT ('') NULL,
    [wProvince]               VARCHAR (50)    CONSTRAINT [DF__mAgent__wNationO__34B3CB38] DEFAULT ('') NULL,
    [wLang1]                  VARCHAR (50)    CONSTRAINT [DF__mAgent__wLang1__2DE6D218] DEFAULT ('') NULL,
    [wLang2]                  VARCHAR (50)    CONSTRAINT [DF__mAgent__wLang2__2EDAF651] DEFAULT ('') NULL,
    [wEmail]                  NVARCHAR (50)   NULL,
    [wRemark]                 NVARCHAR (500)  NULL,
    [wGroupRemark]            NVARCHAR (2000) CONSTRAINT [DF__mAgent__wGroupRe__284DF453] DEFAULT ('') NULL,
    [wWebPassword]            VARCHAR (64)    CONSTRAINT [DF__mAgent__wWebPass__31B762FC] DEFAULT ('') NULL,
    [wAgentLevel]             INT             CONSTRAINT [DF__mAgent__wAgentLevel] DEFAULT ((0)) NOT NULL,
    [wUpLvlAgentCodeIn]       VARCHAR (14)    NULL,
    [wIntroducerCodeIn]       VARCHAR (14)    CONSTRAINT [DF__mAgent__wIntrodu__2A363CC5] DEFAULT ('') NULL,
    [wIntroducerCodeIn2]      VARCHAR (14)    NULL,
    [wIntroducerRemark]       NVARCHAR (200)  NULL,
    [wAllLevelAgentCodeIn]    VARCHAR (200)   NULL,
    [wMemberCardNo]           VARCHAR (50)    CONSTRAINT [DF__mAgent__wMemberC__2942188C] DEFAULT ('') NULL,
    [wAuComm]                 CHAR (1)        CONSTRAINT [DF__mAgent__wAuComm__2B2A60FE] DEFAULT ('N') NULL,
    [wAuStore]                CHAR (1)        CONSTRAINT [DF__mAgent__wAuStore__2C1E8537] DEFAULT ('N') NULL,
    [wAuIOU]                  CHAR (1)        CONSTRAINT [DF__mAgent__wAuIOU__2D12A970] DEFAULT ('N') NULL,
    [wAuRoom]                 CHAR (1)        CONSTRAINT [DF__mAgent__wAuRoom__2E06CDA9] DEFAULT ('N') NULL,
    [wAuTicket]               CHAR (1)        CONSTRAINT [DF__mAgent__wAuTicke__2EFAF1E2] DEFAULT ('N') NULL,
    [wAuExp]                  CHAR (1)        CONSTRAINT [DF__mAgent__wAuExp__2FEF161B] DEFAULT ('N') NULL,
    [wAuStoreBook]            CHAR (1)        CONSTRAINT [DF__mAgent__wAuStore__30E33A54] DEFAULT ('N') NULL,
    [wAuOther]                CHAR (1)        CONSTRAINT [DF__mAgent__wAuOther__31D75E8D] DEFAULT ('N') NULL,
    [wAuOtherRemark]          NVARCHAR (100)  CONSTRAINT [DF__mAgent__wAuOther__32CB82C6] DEFAULT ('') NULL,
    [wRelateAgentCodeIn]      VARCHAR (14)    CONSTRAINT [DF__mAgent__wRelateA__2102A39D] DEFAULT ('') NULL,
    [wAccountType]            VARCHAR (10)    CONSTRAINT [DF__mAgent__wAgentTy__21F6C7D6] DEFAULT ('') NULL,
    [wAccountType1]           VARCHAR (10)    NULL,
    [wCreateDate]             DATETIME2 (7)   NOT NULL,
    [wTerminateDate]          DATETIME2 (7)   NULL,
    [wLineGrp]                NVARCHAR (10)   NULL,
    [wStatus]                 CHAR (1)        CONSTRAINT [DF__mAgent__wStatus__3587F3E0] DEFAULT ('A') NOT NULL,
    [wCurAgentCodeIn]         VARCHAR (14)    CONSTRAINT [DF__tmp_ms_xx__wCurA__46B41690] DEFAULT ('') NULL,
    [wCurAgentCode]           NVARCHAR (20)   CONSTRAINT [DF__tmp_ms_xx__wCurA__47A83AC9] DEFAULT ('') NULL,
    [wType]                   VARCHAR (50)    CONSTRAINT [DF__mAgent__wType__35A7EF71] DEFAULT ('') NULL,
    [wUpdBy]                  BIGINT          NULL,
    [wUpdDt]                  DATETIME2 (7)   CONSTRAINT [DF__mAgent__wUpdDt__49B9D516] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wTelSMS_IOU]             VARCHAR (200)   CONSTRAINT [DF__mAgent__wTelSMS___7BC7C8A4] DEFAULT ('') NULL,
    [wStoreLock]              CHAR (1)        CONSTRAINT [DF__mAgent__wStoreLo__471EF63B] DEFAULT ('N') NOT NULL,
    [wStoreNegative]          CHAR (1)        CONSTRAINT [DF__mAgent__wStockNe__48131A74] DEFAULT ('N') NOT NULL,
    [wSort1]                  NVARCHAR (20)   NULL,
    [wSort2]                  NVARCHAR (20)   NULL,
    [wSort3]                  NVARCHAR (20)   NULL,
    [wShareJoinDate]          DATETIME2 (7)   NULL,
    [wIsShareGrp]             CHAR (1)        CONSTRAINT [DF_mAgent_wIsShareGrp] DEFAULT ('N') NULL,
    [wShareLevel]             INT             NULL,
    [wStoreAmt]               NUMERIC (18, 6) NULL,
    [wStoreNoInt]             VARCHAR (1)     CONSTRAINT [DF__mAgent__wStoreNoInt] DEFAULT ('N') NOT NULL,
    [wTelSMS_Exp]             VARCHAR (200)   CONSTRAINT [DF__mAgent__wTelSMS___606070A8] DEFAULT ('') NULL,
    [wSmsSingleRoom]          CHAR (1)        CONSTRAINT [DF__mAgent__wSmsSing__5D8403FD] DEFAULT ('N') NULL,
    [wTelOther]               NVARCHAR (200)  CONSTRAINT [DF__mAgent__wTelOthe__615494E1] DEFAULT ('') NULL,
    [wIntroducerStaff]        NVARCHAR (50)   CONSTRAINT [DF__mAgent__wIntrodu__6248B91A] DEFAULT ('') NULL,
    [wAuthIdentity]           VARCHAR (10)    CONSTRAINT [DF__mAgent__wAuthIde__5F6C4C6F] DEFAULT ('AUTH') NULL,
    [wCity]                   NVARCHAR (20)   CONSTRAINT [DF__mAgent__wCity__5E782836] DEFAULT ('') NULL,
    [wAuthBy]                 BIGINT          NULL,
    [wInternalRemark]         NVARCHAR (200)  NULL,
    [wGroupNo]                NVARCHAR (15)   NULL,
    [wAgentNo]                NVARCHAR (20)   NULL,
    [wAgentCode_Src]          NVARCHAR (20)   NULL,
    [wAgentCode_Old]          NVARCHAR (20)   NULL,
    [wShareGrp]               NVARCHAR (10)   NULL,
    [wAgentCode_Display]      NVARCHAR (30)   NULL,
    [wInternalUse]            CHAR (1)        CONSTRAINT [DF_mAgent_wInternalUse] DEFAULT ('N') NULL,
    [wAcctType]               VARCHAR (30)    NULL,
    [wAppliedBy]              NVARCHAR (30)   NULL,
    [wTitle]                  NVARCHAR (30)   NULL,
    [wTitleOther]             NVARCHAR (30)   NULL,
    [wLastName]               NVARCHAR (30)   NULL,
    [wFirstName]              NVARCHAR (30)   NULL,
    [wPinyin]                 NVARCHAR (30)   NULL,
    [wPhoneOthers]            NVARCHAR (30)   NULL,
    [wPhoneSameAsSms]         NVARCHAR (30)   NULL,
    [wSmsTested]              VARCHAR (10)    NULL,
    [wWeibo]                  NVARCHAR (30)   NULL,
    [wQQ]                     VARCHAR (30)    NULL,
    [wFacebook]               NVARCHAR (30)   NULL,
    [wOtherSocialMedia]       NVARCHAR (30)   NULL,
    [wPostalCode]             VARCHAR (50)    NULL,
    [wStaffReferral]          NVARCHAR (30)   NULL,
    [wSpokenLang]             VARCHAR (50)    NULL,
    [wSpokenOther]            NVARCHAR (50)   NULL,
    [wWrittenLang]            VARCHAR (50)    NULL,
    [wContactMethod]          VARCHAR (50)    NULL,
    [wHasNameCard]            BIT             NULL,
    [wDtCrt]                  DATETIME2 (7)   NULL,
    [wDtApproved]             DATETIME2 (7)   NULL,
    [wCountry]                NVARCHAR (50)   NULL,
    [wTempAppId]              INT             NULL,
    [wPassptExpiry]           DATE            NULL,
    [wApprovedby]             BIGINT          NULL,
    [wCrtby]                  BIGINT          NULL,
    [wCanBeElite]             CHAR (1)        CONSTRAINT [DF_mAgent_wCanBeElite] DEFAULT ('N') NULL,
    [wIsInterestedInGoft]     CHAR (1)        CONSTRAINT [DF_mAgent_wIsInterestedInGoft] DEFAULT ('N') NULL,
    [wIsBindingMobileSunApps] CHAR (1)        CONSTRAINT [DF_mAgent_wIsBindingMobileSunApps] DEFAULT ('N') NULL,
    [wIsNameCardProvided]     CHAR (1)        CONSTRAINT [DF_mAgent_wIsNameCardProvided] DEFAULT ('N') NULL,
    [wOverseasVIPExp]         CHAR (1)        CONSTRAINT [DF_mAgent_wOverseasVIPExp] DEFAULT ('N') NULL,
    [wOverseasVIPExpDtl]      NVARCHAR (50)   NULL,
    [wAgentType]              VARCHAR (15)    NULL,
    [wLevelType]              VARCHAR (50)    NULL,
    [wHoldStoreCashChip]      NUMERIC (18, 6) CONSTRAINT [DF_mAgent_wHoldStoreCashChip] DEFAULT ((0)) NULL,
    [wOperateAppsPwd]         VARCHAR (64)    NULL,
    [wFailCnt]                SMALLINT        NULL,
    [wOperateAppsDeviceID]    VARCHAR (64)    NULL,
    [wTelSMS_OpIntroducer]    VARCHAR (200)   NULL,
    [wStoreNegativeAmt]       DECIMAL (18, 4) NULL,
    [wIVRPwd]                 VARCHAR (64)    NULL,
    [wOccupation]             NVARCHAR (50)   NULL,
    [wAssetsReport]           NVARCHAR (100)  NULL,
    [wOverseasTimes]          VARCHAR (50)    NULL,
    [wOverseasArea]           NVARCHAR (200)  NULL,
    [wOverseasFrequency]      NVARCHAR (30)   NULL,
    [wOtherCageCredit]        NVARCHAR (50)   NULL,
    [wOtherCage]              NVARCHAR (200)  NULL,
    [wOtherCageType]          VARCHAR (50)    NULL,
    [wPost]                   NVARCHAR (50)   NULL,
    [wAuShopping]             CHAR (1)        CONSTRAINT [DF_mAgent_wAuShopping] DEFAULT ('N') NULL,
    [wTelSMS_Foreign]         VARCHAR (200)   NULL,
    [wCounty]                 NVARCHAR (50)   NULL,
    [wIOUContractNo]          NVARCHAR (50)   NULL,
    [wCashIOUContractNo]      NVARCHAR (50)   NULL,
    [wRelation]               NVARCHAR (50)   NULL,
    [wRelativeName]           NVARCHAR (30)   NULL,
    [wRelativeDepartment]     NVARCHAR (50)   NULL,
    [wAgentCreateAmt]         NVARCHAR (20)   NULL,
    [wOperateBidPwd]          VARCHAR (64)    NULL,
    [wPercentAgent]           NVARCHAR (20)   NULL,
    [wPercentPlayer]          NVARCHAR (20)   NULL,
    [wIsDirectCreditAcc]      CHAR (1)        CONSTRAINT [DF_mAgent_wIsDirectCreditAcc] DEFAULT ('N') NULL,
    [wNoIVR]                  VARCHAR (1)     CONSTRAINT [DF_mAgent_wNoIVR] DEFAULT ('N') NULL,
    [wImportRid]              BIGINT          NULL,
    [wFormNumber]             VARCHAR (20)    NULL,
    [wViewGrp]                NVARCHAR (10)   NULL,
    [wWeChat]                 NVARCHAR (30)   NULL,
    [wIDExpireDate]           DATE            NULL,
    [wExpTerminate]           CHAR (1)        NULL,
    [wExpAutoTransfer]        CHAR (1)        NULL,
    [wSMS_Remark]             NVARCHAR (50)   NULL,
    [wWhatsapp]               VARCHAR (50)    NULL,
    [wLine]                   VARCHAR (50)    NULL,
    [wExpireDatetime]         DATETIME2 (7)   NULL,
    [wEliteMember]            VARCHAR (15)    NULL,
    [wOthersIDType]           NVARCHAR (50)   NULL,
    [wTelebetCurrCode]        VARCHAR (3)     NULL,
    [wIsSysTelbPw]            CHAR (1)        NULL,
    [wTelbCashType]           VARCHAR (10)    NULL,
    [wLvl2CreditContractNo]   NVARCHAR (100)  NULL,
    CONSTRAINT [PK__mAgent__1CBC4616] PRIMARY KEY NONCLUSTERED ([RowID] ASC) ON [PRIMARY],
    CONSTRAINT [mAgent_idx2] UNIQUE CLUSTERED ([wAgentCodeIn] ASC) ON [PRIMARY]
);




































GO



GO



GO



GO



GO



GO



GO



GO



GO



GO



GO



GO

GO



GO



GO



GO



GO



GO



GO



GO



GO



GO



GO



GO



GO



GO

GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'A-Active, T-Terminate, I-InActive', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgent', @level2type = N'COLUMN', @level2name = N'wStatus';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'AUTH,BOSS,STAFF', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mAgent', @level2type = N'COLUMN', @level2name = N'wAuthIdentity';


GO
CREATE UNIQUE NONCLUSTERED INDEX [UQ_mAgent_wImportRid]
    ON [dbo].[mAgent]([wImportRid] ASC) WHERE ([wImportRid] IS NOT NULL);


GO
CREATE NONCLUSTERED INDEX [Pk_AgentType2]
    ON [dbo].[mAgent]([wType] ASC)
    INCLUDE([wAgentCode], [wAgentCodeIn], [wCName], [wCreateDate], [wEName], [wLang1], [wLang2], [wTel]);


GO
CREATE NONCLUSTERED INDEX [PK_AgentType]
    ON [dbo].[mAgent]([wAgentLevel] ASC, [wType] ASC)
    INCLUDE([wAgentCodeIn], [wIntroducerCodeIn], [wIntroducerCodeIn2]);


GO
CREATE NONCLUSTERED INDEX [mAgent_idx8]
    ON [dbo].[mAgent]([wUpLvlAgentCodeIn] ASC, [wStatus] ASC, [wType] ASC);


GO
CREATE NONCLUSTERED INDEX [mAgent_idx7]
    ON [dbo].[mAgent]([wStatus] ASC, [wType] ASC)
    INCLUDE([wAgentCode], [wAgentCode_Old], [wAgentCode_Src], [wAgentCodeIn], [wLineGrp], [wRelateAgentCodeIn]);


GO
CREATE NONCLUSTERED INDEX [mAgent_idx6]
    ON [dbo].[mAgent]([wGroupNo] ASC, [wAgentNo] ASC);


GO
CREATE NONCLUSTERED INDEX [mAgent_idx5]
    ON [dbo].[mAgent]([wAgentCode_Src] ASC);


GO
CREATE NONCLUSTERED INDEX [mAgent_idx4]
    ON [dbo].[mAgent]([wAgentCode_Old] ASC);


GO
CREATE NONCLUSTERED INDEX [mAgent_idx3]
    ON [dbo].[mAgent]([wLineGrp] ASC);


GO
CREATE NONCLUSTERED INDEX [mAgent_idx_MarkerListTran2]
    ON [dbo].[mAgent]([wAgentCode] ASC, [wStatus] ASC);


GO
CREATE NONCLUSTERED INDEX [mAgent_idx]
    ON [dbo].[mAgent]([wAllLevelAgentCodeIn] ASC);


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
CREATE NONCLUSTERED INDEX [mAgent_idx9]
    ON [dbo].[mAgent]([wAgentCodeIn] ASC)
    INCLUDE([wExpAutoTransfer], [wIsDirectCreditAcc], [wIVRPwd], [wLvl2CreditContractNo], [wStatus], [wType])
    ON [PRIMARY];

