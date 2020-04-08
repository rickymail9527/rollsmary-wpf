CREATE TABLE [dbo].[AgentMDInfo]
(
[RowID] [bigint] NOT NULL,
[RefRID] [bigint] NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Feature] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Address] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PostCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AccountBook] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AccountBookRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Character] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AgentExperience] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_AgentMDInfo_CName] DEFAULT (''),
[EName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentMDInfo_EName] DEFAULT (''),
[NickName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentMDInfo_NickName] DEFAULT (''),
[Sex] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentMDInfo_Sex] DEFAULT (''),
[BirthDate] [date] NULL,
[AgentType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentMDInfo_AgentType] DEFAULT (''),
[AccountType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentMDInfo_AccountType] DEFAULT (''),
[Nationality] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentMDInfo_Nationality] DEFAULT (''),
[IDType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentMDInfo_IDType] DEFAULT (''),
[IDNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentMDInfo_IDNo] DEFAULT (''),
[PassptExpiry] [date] NULL,
[Lang1] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentMDInfo_Lang1] DEFAULT (''),
[Email] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentMDInfo_Email] DEFAULT (''),
[SMS_Remark] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentMDInfo_SMS_Remark] DEFAULT (''),
[QQ] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentMDInfo_QQ] DEFAULT (''),
[WeChat] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentMDInfo_WeChat] DEFAULT (''),
[Whatsapp] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentMDInfo_Whatsapp] DEFAULT (''),
[Line] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentMDInfo_Line] DEFAULT (''),
[ProvinceCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentMDInfo_ProvinceCode] DEFAULT (''),
[CityCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentMDInfo_CityCode] DEFAULT (''),
[CountyCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentMDInfo_CountyCode] DEFAULT (''),
[LoyaltyRating] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentMDInfo_LoyaltyRating] DEFAULT (''),
[FundSourceRemark] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentMDInfo_FundSourceRemark] DEFAULT ('')
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE TRIGGER [dbo].[trAgentMDInfoLog] ON [dbo].[AgentMDInfo]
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
        	SELECT RowID,AgentCodeIn FROM inserted 
            UNION
            (SELECT RowID,AgentCodeIn FROM deleted 
			WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId,@sAgentCodeIn
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sAgentCodeIn
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
ALTER TABLE [dbo].[AgentMDInfo] ADD CONSTRAINT [PK_AgentMDInfo] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'資金來源', 'SCHEMA', N'dbo', 'TABLE', N'AgentMDInfo', 'COLUMN', N'FundSourceRemark'
GO
EXEC sp_addextendedproperty N'MS_Description', N'股東 A+ = 沒有在其他機關入股或有批額及有轉碼  = SHARE_S
股東 A   = 有在其他機關有批額及有轉碼  = SHARE_A
股東 B   = 有在其他機關入股  = SHARE_B
股東 C   = 在其他機關業績高於本公司 = SHARE_C

代理 A   = 沒有在其他機關入股或有批額及有轉碼 = AGENT_A
代理 B   = 有在其他機關有批額及有轉碼  = AGENT_B
代理 C   = 在其他機關業績高於本公司 = AGENT_C', 'SCHEMA', N'dbo', 'TABLE', N'AgentMDInfo', 'COLUMN', N'LoyaltyRating'
GO
