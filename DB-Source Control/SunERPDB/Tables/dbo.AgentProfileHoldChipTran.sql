CREATE TABLE [dbo].[AgentProfileHoldChipTran]
(
[RowID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RequestRefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[HoldType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ExpiryType] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ExpiryDate] [date] NOT NULL,
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[HoldChipAmt] [numeric] (18, 4) NOT NULL,
[FreezeUUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileHoldChipTran_HoldUUID] DEFAULT (''),
[UnFreezeUUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileHoldChipTran_UnHoldUUID] DEFAULT (''),
[ConfirmBy] [bigint] NOT NULL,
[ConfirmCompNo] [int] NOT NULL,
[HoldStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecKey] [varchar] (36) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileHoldChipTran_RecKey] DEFAULT (''),
[UpdDataSource] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileHoldChipTran_UpdDataSource] DEFAULT (''),
[UpdDataAction] [int] NOT NULL CONSTRAINT [DF_AgentProfileHoldChipTran_UpdDataAction] DEFAULT ((1)),
[UpdUUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileHoldChipTran_UpdUUID] DEFAULT (''),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_AgentProfileHoldChipTran_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treAgentProfileHoldChipTran] ON [dbo].[AgentProfileHoldChipTran]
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
        	SELECT RowID, AgentCodeIn, UpdDt FROM inserted
            UNION
            (SELECT RowID, AgentCodeIn, UpdDt FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sAgentCodeIn, @sUpdDt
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
	        
            FETCH NEXT FROM curData INTO @sRowId, @sAgentCodeIn, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
ALTER TABLE [dbo].[AgentProfileHoldChipTran] ADD CONSTRAINT [PK_AgentProfileHoldChipTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'凍結的eCapitalTran 的wGuid', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileHoldChipTran', 'COLUMN', N'FreezeUUID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'unique唯一Key,可以用於新增後找回RowID', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileHoldChipTran', 'COLUMN', N'RecKey'
GO
EXEC sp_addextendedproperty N'MS_Description', N'解凍的eCapitalTran 的wGuid', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileHoldChipTran', 'COLUMN', N'UnFreezeUUID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'0沒有更新, 
1有更新,
', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileHoldChipTran', 'COLUMN', N'UpdDataAction'
GO
EXEC sp_addextendedproperty N'MS_Description', N'更新來源', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileHoldChipTran', 'COLUMN', N'UpdDataSource'
GO
EXEC sp_addextendedproperty N'MS_Description', N'一次更新一個 Guild', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileHoldChipTran', 'COLUMN', N'UpdUUID'
GO
