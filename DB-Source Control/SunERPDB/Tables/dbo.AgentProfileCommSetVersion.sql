CREATE TABLE [dbo].[AgentProfileCommSetVersion]
(
[RowID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersion_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersion_AgentCodeIn] DEFAULT (''),
[UpLvlAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersion_UpLvlAgentCodeIn] DEFAULT (''),
[ProfileTranType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersion_ProfileTranType] DEFAULT (''),
[CageYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersion_CageYear] DEFAULT (''),
[CageMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersion_CageMonth] DEFAULT (''),
[CommSetVersion] [int] NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersion_CommSetVersion] DEFAULT ((0)),
[EnableAppsSetting] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersion_EnableAppsSetting] DEFAULT (''),
[UpdUUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCommSetVersion_UpdUUID] DEFAULT (''),
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE   TRIGGER [dbo].[treAgentProfileCommSetVersion] ON [dbo].[AgentProfileCommSetVersion]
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
ALTER TABLE [dbo].[AgentProfileCommSetVersion] ADD CONSTRAINT [PK_AgentProfileCommSetVersion] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'股東', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersion', 'COLUMN', N'AgentCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'月份(賬房)', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersion', 'COLUMN', N'CageMonth'
GO
EXEC sp_addextendedproperty N'MS_Description', N'年份(賬房)', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersion', 'COLUMN', N'CageYear'
GO
EXEC sp_addextendedproperty N'MS_Description', N'版本(按AgentCodeIn,CageYear, CageMonth遞增)', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersion', 'COLUMN', N'CommSetVersion'
GO
EXEC sp_addextendedproperty N'MS_Description', N'股東是否可在APP進行修改(此版本的)', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersion', 'COLUMN', N'EnableAppsSetting'
GO
EXEC sp_addextendedproperty N'MS_Description', N'I 自己/D下線預設', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersion', 'COLUMN', N'ProfileTranType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'一次更新一個 Guild', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersion', 'COLUMN', N'UpdUUID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'代理', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCommSetVersion', 'COLUMN', N'UpLvlAgentCodeIn'
GO
