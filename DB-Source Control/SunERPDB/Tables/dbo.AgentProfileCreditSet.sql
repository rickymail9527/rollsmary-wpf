CREATE TABLE [dbo].[AgentProfileCreditSet]
(
[RowID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileCreditSet_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCreditSet_AgentCodeIn] DEFAULT (''),
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCreditSet_CurrCode] DEFAULT (''),
[CreditAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentProfileCreditSet_CreditAmt] DEFAULT ((0)),
[CreditAmtTemp] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentProfileCreditSet_CreditAmtTemp] DEFAULT ((0)),
[CreditSetHistRID] [bigint] NOT NULL CONSTRAINT [DF_AgentProfileCreditSet_CreditSetHistRID] DEFAULT ((0)),
[CreditStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCreditSet_CreditStatus] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCreditSet_RecStatus] DEFAULT ((0)),
[RecKey] [varchar] (36) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCreditSet_RecKey] DEFAULT (''),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_AgentProfileCreditSet_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileCreditSet_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  TRIGGER [dbo].[treAgentProfileCreditSet] ON [dbo].[AgentProfileCreditSet]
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
ALTER TABLE [dbo].[AgentProfileCreditSet] ADD CONSTRAINT [PK_AgentProfileCreditSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'代理 ', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCreditSet', 'COLUMN', N'AgentCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'批額(審批過的)', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCreditSet', 'COLUMN', N'CreditAmt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'批額(未審批的)', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCreditSet', 'COLUMN', N'CreditAmtTemp'
GO
EXEC sp_addextendedproperty N'MS_Description', N'當前批額的SetHistRID AgentProfileCreditSetHist.RowID', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCreditSet', 'COLUMN', N'CreditSetHistRID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'批額狀態(O/C)', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCreditSet', 'COLUMN', N'CreditStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'貨幣,批額現時跟貨幣', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCreditSet', 'COLUMN', N'CurrCode'
GO
EXEC sp_addextendedproperty N'MS_Description', N'unique唯一Key,可以用於新增後找回RowID', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCreditSet', 'COLUMN', N'RecKey'
GO
EXEC sp_addextendedproperty N'MS_Description', N'A/T', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCreditSet', 'COLUMN', N'RecStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'批額設定', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCreditSet', 'COLUMN', N'RowID'
GO
