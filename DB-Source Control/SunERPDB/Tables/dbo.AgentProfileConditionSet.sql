CREATE TABLE [dbo].[AgentProfileConditionSet]
(
[RowID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileConditionSet_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileConditionSet_AgentCodeIn] DEFAULT (''),
[ProfileTranType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileConditionSet_ProfileTranType] DEFAULT (''),
[IsDefaultSetting] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileConditionSet_IsDefaultSetting] DEFAULT (''),
[IsBeforeMarkerNotify] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileConditionSet_IsBeforeMarkerNotify] DEFAULT (''),
[IsHoldCredit] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileConditionSet_IsHoldCredit] DEFAULT (''),
[MarkerReturnDay] [int] NOT NULL CONSTRAINT [DF_AgentProfileConditionSet_MarkerReturnDay] DEFAULT ((0)),
[IsMappingAssistantContact] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileConditionSet_IsMappingAssistantContact] DEFAULT (''),
[IsChipIOrCashNotify] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileConditionSet_IsChipIOrCashNotify] DEFAULT (''),
[IsReceiveCashCheckInSMS] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileConditionSet_IsReceiveCashCheckInSMS] DEFAULT (''),
[IsReceivePromoSMS] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileConditionSet_IsReceivePromoSMS] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileConditionSet_RecStatus] DEFAULT ((0)),
[RecKey] [varchar] (36) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileConditionSet_RecKey] DEFAULT (''),
[UpdDataSource] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileConditionSet_UpdDataSource] DEFAULT (''),
[UpdDataAction] [int] NOT NULL CONSTRAINT [DF_AgentProfileConditionSet_UpdDataAction] DEFAULT ((1)),
[UpdUUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileConditionSet_UpdUUID] DEFAULT (''),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_AgentProfileConditionSet_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileConditionSet_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treAgentProfileConditionSet] ON [dbo].[AgentProfileConditionSet]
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
ALTER TABLE [dbo].[AgentProfileConditionSet] ADD CONSTRAINT [PK_AgentProfileConditionSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'代理 ', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileConditionSet', 'COLUMN', N'AgentCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'出碼必須電話通知', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileConditionSet', 'COLUMN', N'IsBeforeMarkerNotify'
GO
EXEC sp_addextendedproperty N'MS_Description', N'離場存單/取現通知', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileConditionSet', 'COLUMN', N'IsChipIOrCashNotify'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Y/N ', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileConditionSet', 'COLUMN', N'IsDefaultSetting'
GO
EXEC sp_addextendedproperty N'MS_Description', N'停用批額', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileConditionSet', 'COLUMN', N'IsHoldCredit'
GO
EXEC sp_addextendedproperty N'MS_Description', N'配對助手接觸', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileConditionSet', 'COLUMN', N'IsMappingAssistantContact'
GO
EXEC sp_addextendedproperty N'MS_Description', N'接收現金開工信息', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileConditionSet', 'COLUMN', N'IsReceiveCashCheckInSMS'
GO
EXEC sp_addextendedproperty N'MS_Description', N'接收公司推廣訊息', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileConditionSet', 'COLUMN', N'IsReceivePromoSMS'
GO
EXEC sp_addextendedproperty N'MS_Description', N'回M數期', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileConditionSet', 'COLUMN', N'MarkerReturnDay'
GO
EXEC sp_addextendedproperty N'MS_Description', N'I 自己/D下線預設', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileConditionSet', 'COLUMN', N'ProfileTranType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'unique唯一Key,可以用於新增後找回RowID', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileConditionSet', 'COLUMN', N'RecKey'
GO
EXEC sp_addextendedproperty N'MS_Description', N'A/T', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileConditionSet', 'COLUMN', N'RecStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'AgentProfileConditionSet  下線戶口條件設定', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileConditionSet', 'COLUMN', N'RowID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'0沒有更新, 
1有更新,
', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileConditionSet', 'COLUMN', N'UpdDataAction'
GO
EXEC sp_addextendedproperty N'MS_Description', N'更新來源', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileConditionSet', 'COLUMN', N'UpdDataSource'
GO
EXEC sp_addextendedproperty N'MS_Description', N'一次更新一個 Guild', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileConditionSet', 'COLUMN', N'UpdUUID'
GO
