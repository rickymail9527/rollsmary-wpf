CREATE TABLE [dbo].[mCustomer]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCustCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wCustEName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wNickName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFeatureRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLikeRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAddress] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mCustomer_wAddress__257187C8] DEFAULT (''),
[wOccupation] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPost] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSex] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mCustomer__wSex__245D69DE] DEFAULT (''),
[wBirthDate] [date] MASKED WITH (FUNCTION = 'default()') NULL,
[wBirthNationality] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mCustomer__wBirthNationa__2CF2ADDF] DEFAULT (''),
[wIDType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mCustomer__wIDType__33BFA6FG] DEFAULT (''),
[wIDNationality] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mCustomer__wNationa__2CF3ADDG] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mCustomer__wUpdD__6BD9E2F0] DEFAULT ([dbo].[fnUTC8Now]()),
[wIDNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wEliteCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wGroup] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wImportRid] [bigint] NULL,
[wIsTelbet] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCustomer__wIsTe__6CCE0729] DEFAULT ('N'),
[wTelbCustomerID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTelbPw] [varchar] (64) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTelbSMS] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTelbCreditType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTelbCredit] [numeric] (18, 4) NULL,
[wTelbExpireDate] [date] NULL,
[wTelbCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTelbWrittenLang] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wGameOpUserId] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTelbBPlayRatio] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mCustomer__wTelb__4D41E3E5] DEFAULT ((0)),
[wTelbCustomerNumID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTelbShadowLoginID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTelbShadowLoginPw] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCreateDateTime] [datetime2] NULL,
[wTelbNotifyAgent] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsSysTelbPw] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_mCustomer_wIsSysTelbPw] DEFAULT ('Y'),
[wToUpdateRID] [bigint] NULL CONSTRAINT [DF_mCustomer_wToUpdateRID] DEFAULT (NULL),
[wRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_mCustomer_wRemark] DEFAULT (''),
[wIsTelbPremiumAcc] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCustomer_wIsTelbPremiumAcc] DEFAULT ('N'),
[wUpLvlCustomerRid] [bigint] NOT NULL CONSTRAINT [DF_mCustomer_wUpLvlCustomerRid] DEFAULT ((0)),
[wTelbAcctVer] [int] NOT NULL CONSTRAINT [DF_mCustomer_wTelbAccVer] DEFAULT ((0)),
[wPlatform] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCustomer_wPlatform] DEFAULT (''),
[wIsCertification] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCustomer_wIsCertification] DEFAULT ('N')
) ON [PRIMARY]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[trmCustomerLog] ON [dbo].[mCustomer]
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
        	SELECT 
            	RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt, 
                (SELECT * FROM inserted WHERE RowID = i.RowID FOR XML AUTO) AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = i.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	inserted i
            UNION
        	SELECT 
            	RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wUpdBy, wUpdDt, 
                '' AS wContentNew,
				(SELECT * FROM deleted WHERE RowID = d.RowID FOR XML AUTO) AS wContentOld
            FROM 
            	deleted d
            WHERE
            	@sEventType = 'd'
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt, @sContentNew, @sContentOld
        WHILE (@@FETCH_STATUS = 0) BEGIN
            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt, @sContentNew, @sContentOld
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
ALTER TABLE [dbo].[mCustomer] ADD CONSTRAINT [PK_mCustomer] PRIMARY KEY CLUSTERED  ([RowID]) WITH (ALLOW_PAGE_LOCKS=OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_mCustomer01] ON [dbo].[mCustomer] ([wAgentCodeIn]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_mCustomer03] ON [dbo].[mCustomer] ([wAgentCodeIn], [wTelbCustomerID], [wCustCName], [wStatus], [wUpdDt], [wIsTelbet]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_mCustomer05] ON [dbo].[mCustomer] ([wCustCName]) ON [PRIMARY]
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
CREATE UNIQUE NONCLUSTERED INDEX [UQ_mCustomer_wImportRid] ON [dbo].[mCustomer] ([wImportRid]) WHERE ([wImportRid] IS NOT NULL) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_mCustomer02] ON [dbo].[mCustomer] ([wStatus]) INCLUDE ([RowID], [wCustCName]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'''Is Real Certification 實名登記''', 'SCHEMA', N'dbo', 'TABLE', N'mCustomer', 'COLUMN', N'wIsCertification'
GO
EXEC sp_addextendedproperty N'MS_Description', N'''SCM,SCDN''', 'SCHEMA', N'dbo', 'TABLE', N'mCustomer', 'COLUMN', N'wPlatform'
GO
SET ANSI_NULLS ON
GO
SET ANSI_PADDING ON
GO
SET ANSI_WARNINGS ON
GO
SET ARITHABORT ON
GO
SET CONCAT_NULL_YIELDS_NULL ON
GO
SET NUMERIC_ROUNDABORT OFF
GO
SET QUOTED_IDENTIFIER ON
GO
