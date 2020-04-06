CREATE TABLE [dbo].[AgentProfileOverdueMarkerSet]
(
[RowID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileOverdueMarkerSet_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileOverdueMarkerSet_AgentCodeIn] DEFAULT (''),
[IsOverdueMarkerNotify] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileOverdueMarkerSet_IsOverdueMarkerNotify] DEFAULT (''),
[IOUOverdueDay] [int] NOT NULL CONSTRAINT [DF_AgentProfileOverdueMarkerSet_IOUOverdueDay] DEFAULT ((0)),
[OverIOUAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentProfileOverdueMarkerSet_OverIOUAmout] DEFAULT ((0)),
[IsChipBNotify] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileOverdueMarkerSet_IsChipBNotify] DEFAULT (''),
[IsReturnIOUNotify] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileOverdueMarkerSet_IsReturnIOUNotify] DEFAULT (''),
[IsCashInRolling] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileOverdueMarkerSet_IsCashInRolling] DEFAULT (''),
[UpdDataSource] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileOverdueMarkerSet_UpdDataSource] DEFAULT (''),
[UpdDataAction] [int] NOT NULL CONSTRAINT [DF_AgentProfileOverdueMarkerSet_UpdDataAction] DEFAULT ((1)),
[UpdUUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileOverdueMarkerSet_UpdUUID] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileOverdueMarkerSet_RecStatus] DEFAULT ((0)),
[RecKey] [varchar] (36) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileOverdueMarkerSet_RecKey] DEFAULT (''),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_AgentProfileOverdueMarkerSet_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileOverdueMarkerSet_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treAgentProfileOverdueMarkerSet] ON [dbo].[AgentProfileOverdueMarkerSet]
WITH EXECUTE AS CALLER
FOR INSERT, UPDATE, DELETE
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sNow datetime = getdate()
	DECLARE @sContext_info varbinary(128)
        
	SET @sContext_info = CONTEXT_INFO()

	IF @sContext_info IS NULL OR CAST(@sContext_info AS VARCHAR(128)) <> N'skipTableLog' BEGIN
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
        	SELECT RowID,  AgentCodeIn, UpdBy, UpdDt FROM inserted
            UNION
            (SELECT RowID,  AgentCodeIn, UpdBy, UpdDt FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId,  @sAgentCodeIn, @sUpdBy, @sUpdDt
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId,  @sAgentCodeIn, @sUpdBy, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
ALTER TABLE [dbo].[AgentProfileOverdueMarkerSet] ADD CONSTRAINT [PK_AgentProfileOverdueMarkerSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'代理 ', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileOverdueMarkerSet', 'COLUMN', N'AgentCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'貸款過期天數多於(天)', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileOverdueMarkerSet', 'COLUMN', N'IOUOverdueDay'
GO
EXEC sp_addextendedproperty N'MS_Description', N'現金入場通知 (Y/N)', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileOverdueMarkerSet', 'COLUMN', N'IsCashInRolling'
GO
EXEC sp_addextendedproperty N'MS_Description', N'存取款通知( Y/N)', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileOverdueMarkerSet', 'COLUMN', N'IsChipBNotify'
GO
EXEC sp_addextendedproperty N'MS_Description', N'下線過期出碼通知( Y/N)', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileOverdueMarkerSet', 'COLUMN', N'IsOverdueMarkerNotify'
GO
EXEC sp_addextendedproperty N'MS_Description', N'出回M通知 ( Y/N)', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileOverdueMarkerSet', 'COLUMN', N'IsReturnIOUNotify'
GO
EXEC sp_addextendedproperty N'MS_Description', N'貸款金額多於(金額)', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileOverdueMarkerSet', 'COLUMN', N'OverIOUAmt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'每一行RecordRecKey都不同, 可以用於新增後找回RowID', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileOverdueMarkerSet', 'COLUMN', N'RecKey'
GO
EXEC sp_addextendedproperty N'MS_Description', N'A/T', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileOverdueMarkerSet', 'COLUMN', N'RecStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'AgentProfileRollingSet/AgentProfileMarkerSet下線過期出碼通知', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileOverdueMarkerSet', 'COLUMN', N'RowID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'1直接更新', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileOverdueMarkerSet', 'COLUMN', N'UpdDataAction'
GO
EXEC sp_addextendedproperty N'MS_Description', N'更新來源', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileOverdueMarkerSet', 'COLUMN', N'UpdDataSource'
GO
EXEC sp_addextendedproperty N'MS_Description', N'一次更新一個 Guild', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileOverdueMarkerSet', 'COLUMN', N'UpdUUID'
GO
