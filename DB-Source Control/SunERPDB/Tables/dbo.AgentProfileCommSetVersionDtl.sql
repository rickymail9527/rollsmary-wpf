CREATE TABLE [dbo].[AgentProfileCommSetVersionDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_CrtTimestamp1] DEFAULT ([dbo].[fnUTC8Now]()),
[OrgCrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AgentProfileCommSetVersionRID] [bigint] NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_AgentProfileCommSetVersionRID] DEFAULT ((0)),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_AgentCodeIn] DEFAULT (''),
[ProfileTranType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_ProfileTranType] DEFAULT (''),
[CageYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_CageYear] DEFAULT (''),
[CageMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_CageMonth] DEFAULT (''),
[BaseLevel] [int] NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_BaseLevel] DEFAULT ((0)),
[RollTypeGroup] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_RollTypeGroup] DEFAULT (''),
[LocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_LocationGrp] DEFAULT (''),
[CompNo] [int] NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_CageCodeIn] DEFAULT (''),
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_CurrCode] DEFAULT (''),
[UseAdvanced] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_UseAdvanced] DEFAULT (''),
[CommRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_CommRate] DEFAULT ((0)),
[HavePoint] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_HavePoint] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_RecStatus] DEFAULT ('A'),
[RecKey] [varchar] (36) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_RecKey] DEFAULT (''),
[UpdDataSource] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_UpdDataSource] DEFAULT (''),
[UpdDataAction] [int] NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_UpdDataAction] DEFAULT ((1)),
[OrgUpdUUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_UpdUUID1] DEFAULT (''),
[UpdUUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_UpdUUID] DEFAULT (''),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_UpdBy] DEFAULT ((0)),
[OrgUpdDT] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_UpdDT1] DEFAULT ([dbo].[fnUTC8Now]()),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersionDtl_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE    TRIGGER [dbo].[treAgentProfileCommSetVersionDtl] ON [dbo].[AgentProfileCommSetVersionDtl]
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
        	SELECT RowID, AgentCodeIn, UpdBy, UpdDt FROM inserted
            UNION
            (SELECT RowID, AgentCodeIn, UpdBy, UpdDt FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sAgentCodeIn, @sUpdBy, @sUpdDt
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted 
								    WHERE RowID = @sRowID
									FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * 
									FROM deleted 
									WHERE RowID = @sRowID
									FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sAgentCodeIn, @sUpdBy, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
ALTER TABLE [dbo].[AgentProfileCommSetVersionDtl] ADD CONSTRAINT [PK_AgentProfileCommSetVersionDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'代理 ', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersionDtl', 'COLUMN', N'AgentCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'AgentProfileCommSetVersion.RowID ', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersionDtl', 'COLUMN', N'AgentProfileCommSetVersionRID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'BaseLevel:優先級, 1基本, 2地區, 3公司, 4貨幣', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersionDtl', 'COLUMN', N'BaseLevel'
GO
EXEC sp_addextendedproperty N'MS_Description', N'BaseLevel=1基本/2地區時, CageCodeIn=''''', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersionDtl', 'COLUMN', N'CageCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'月份(賬房)', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersionDtl', 'COLUMN', N'CageMonth'
GO
EXEC sp_addextendedproperty N'MS_Description', N'年份(賬房)', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersionDtl', 'COLUMN', N'CageYear'
GO
EXEC sp_addextendedproperty N'MS_Description', N'佣金(每10萬)', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersionDtl', 'COLUMN', N'CommRate'
GO
EXEC sp_addextendedproperty N'MS_Description', N'BaseLevel=1基本/2地區時, CompNo=0', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersionDtl', 'COLUMN', N'CompNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'貨幣,只有BaseLevel=4貨幣時,CurrCode 才有值', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersionDtl', 'COLUMN', N'CurrCode'
GO
EXEC sp_addextendedproperty N'MS_Description', N'是否有積分Y/N', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersionDtl', 'COLUMN', N'HavePoint'
GO
EXEC sp_addextendedproperty N'MS_Description', N'地區', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersionDtl', 'COLUMN', N'LocationGrp'
GO
EXEC sp_addextendedproperty N'MS_Description', N'更新日期', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersionDtl', 'COLUMN', N'OrgUpdDT'
GO
EXEC sp_addextendedproperty N'MS_Description', N'一次更新一個 Guild', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersionDtl', 'COLUMN', N'OrgUpdUUID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'I 自己/D下線預設', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersionDtl', 'COLUMN', N'ProfileTranType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'每一行RecordRecKey都不同, 可以用於新增後找回RowID', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersionDtl', 'COLUMN', N'RecKey'
GO
EXEC sp_addextendedproperty N'MS_Description', N'A/T', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersionDtl', 'COLUMN', N'RecStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'RollTypeGroup: 股本CAPTITAL/現金CASH/簽碼CHIP', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersionDtl', 'COLUMN', N'RollTypeGroup'
GO
EXEC sp_addextendedproperty N'MS_Description', N'0沒有更新, 按Save時, 如果沒有Record更新, 就會將對應的最大的一層Set這個
1直接更新,
2下一層關聯更新,
3上一層缺的補充.', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersionDtl', 'COLUMN', N'UpdDataAction'
GO
EXEC sp_addextendedproperty N'MS_Description', N'更新來源
SC_API1/2/3/4,
ACTION_CONDSET,
IMPORT: 數據導入', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersionDtl', 'COLUMN', N'UpdDataSource'
GO
EXEC sp_addextendedproperty N'MS_Description', N'更新日期', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersionDtl', 'COLUMN', N'UpdDT'
GO
EXEC sp_addextendedproperty N'MS_Description', N'一次更新一個 Guild', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersionDtl', 'COLUMN', N'UpdUUID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'N基本或Y進階', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersionDtl', 'COLUMN', N'UseAdvanced'
GO
