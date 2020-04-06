CREATE TABLE [dbo].[AgentProfileBPlayRatio]
(
[RowID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ProfileTranType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileBPlayRatio_ProfileTranType] DEFAULT (''),
[BaseLevel] [int] NOT NULL,
[UseAdvanced] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[LocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CompNo] [int] NOT NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CanBPlayMaxRatio] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecKey] [varchar] (36) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileBPlayRatio_RecKey] DEFAULT (''),
[UpdDataSource] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileBPlayRatio_UpdDataSource] DEFAULT (''),
[UpdDataAction] [int] NOT NULL CONSTRAINT [DF_AgentProfileBPlayRatio_UpdDataAction] DEFAULT ((1)),
[UpdUUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileBPlayRatio_UpdUUID] DEFAULT (''),
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treAgentProfileBPlayRatio] ON [dbo].[AgentProfileBPlayRatio]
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
        	SELECT RowID, AgentCodeIn, CompNo, CageCodeIn, UpdBy, UpdDt FROM inserted
            UNION
            (SELECT RowID, AgentCodeIn, CompNo, CageCodeIn, UpdBy, UpdDt FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sAgentCodeIn, @sCompNo, @sCageCodeIn, @sUpdBy, @sUpdDt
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
	        
            FETCH NEXT FROM curData INTO @sRowId, @sAgentCodeIn, @sCompNo, @sCageCodeIn, @sUpdBy, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
ALTER TABLE [dbo].[AgentProfileBPlayRatio] ADD CONSTRAINT [PK_AgentProfileBPlayRatio] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'代理', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileBPlayRatio', 'COLUMN', N'AgentCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'優先級', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileBPlayRatio', 'COLUMN', N'BaseLevel'
GO
EXEC sp_addextendedproperty N'MS_Description', N'CageCodeIn', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileBPlayRatio', 'COLUMN', N'CageCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'最高佔成', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileBPlayRatio', 'COLUMN', N'CanBPlayMaxRatio'
GO
EXEC sp_addextendedproperty N'MS_Description', N'公司編號', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileBPlayRatio', 'COLUMN', N'CompNo'
GO
EXEC sp_addextendedproperty N'MS_Description', N'地區', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileBPlayRatio', 'COLUMN', N'LocationGrp'
GO
EXEC sp_addextendedproperty N'MS_Description', N'I自己/D下線預設', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileBPlayRatio', 'COLUMN', N'ProfileTranType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'unique唯一,可以用於新增後找回RowID', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileBPlayRatio', 'COLUMN', N'RecKey'
GO
EXEC sp_addextendedproperty N'MS_Description', N'A/T', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileBPlayRatio', 'COLUMN', N'RecStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'B仔佔成', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileBPlayRatio', 'COLUMN', N'RowID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'0沒有更新, 
1有更新,
', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileBPlayRatio', 'COLUMN', N'UpdDataAction'
GO
EXEC sp_addextendedproperty N'MS_Description', N'更新來源', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileBPlayRatio', 'COLUMN', N'UpdDataSource'
GO
EXEC sp_addextendedproperty N'MS_Description', N'一次更新一個 Guild', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileBPlayRatio', 'COLUMN', N'UpdUUID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'基本或進階', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileBPlayRatio', 'COLUMN', N'UseAdvanced'
GO
