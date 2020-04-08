CREATE TABLE [dbo].[AgentProfileCreditSetHist]
(
[RowID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileConditionSetCreditHist_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AgentProfileCreditSetRID] [bigint] NOT NULL CONSTRAINT [DF_AgentProfileConditionSetCreditHist_AgentProfileConditionSetRID] DEFAULT ((0)),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileConditionSetCreditHist_AgentCodeIn] DEFAULT (''),
[CageYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileConditionSetCreditHist_CageYear] DEFAULT (''),
[CageMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileConditionSetCreditHist_CageMonth] DEFAULT (''),
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileConditionSetCreditHist_CurrCode] DEFAULT (''),
[IsUpdFromAPPS] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCreditSetHist_IsUpdFromAPPS] DEFAULT (''),
[OrgCreditAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentProfileConditionSetCreditHist_OrgCreditAmt] DEFAULT ((0)),
[CreditAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentProfileConditionSetCreditHist_CreditAmout] DEFAULT ((0)),
[CreditStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileConditionSetCreditHist_CreditStatus] DEFAULT (''),
[Remark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileConditionSetCreditHist_Remark] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileConditionSetCreditHist_RecStatus] DEFAULT ((0)),
[RecKey] [varchar] (36) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCreditSetHist_RecKey] DEFAULT (''),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_AgentProfileConditionSetCreditHist_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileConditionSetCreditHist_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treAgentProfileConditionSetCreditHist] ON [dbo].[AgentProfileCreditSetHist]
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
ALTER TABLE [dbo].[AgentProfileCreditSetHist] ADD CONSTRAINT [PK_AgentProfileConditionSetCreditHist] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'代理 ', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCreditSetHist', 'COLUMN', N'AgentCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'AgentProfileCreditSet.RowID', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCreditSetHist', 'COLUMN', N'AgentProfileCreditSetRID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'批額', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCreditSetHist', 'COLUMN', N'CreditAmt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'批額狀態(O/C/R)', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCreditSetHist', 'COLUMN', N'CreditStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'貨幣', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCreditSetHist', 'COLUMN', N'CurrCode'
GO
EXEC sp_addextendedproperty N'MS_Description', N'是否APPS Update(Y/N)', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCreditSetHist', 'COLUMN', N'IsUpdFromAPPS'
GO
EXEC sp_addextendedproperty N'MS_Description', N'修改前的批額', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCreditSetHist', 'COLUMN', N'OrgCreditAmt'
GO
EXEC sp_addextendedproperty N'MS_Description', N'unique唯一Key,可以用於新增後找回RowID', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCreditSetHist', 'COLUMN', N'RecKey'
GO
EXEC sp_addextendedproperty N'MS_Description', N'A/T', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCreditSetHist', 'COLUMN', N'RecStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'AgentProfileCreditSetHist批額記錄', 'SCHEMA', N'dbo', 'TABLE', N'AgentProfileCreditSetHist', 'COLUMN', N'RowID'
GO
