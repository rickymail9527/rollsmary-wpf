CREATE TABLE [dbo].[mFlowSet]
(
[RowID] [int] NOT NULL IDENTITY(1, 1),
[wFlowCd] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeq] [int] NOT NULL,
[wFunctionCd] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCheckField] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCheckValue] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wQuery] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDisplayModel] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wParamField] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wValueField] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCanNew] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mFlowSet__wCanNe__7F634F5E] DEFAULT ('N'),
[wParamInModel] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wParamInField] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wParamInDllName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wQueryForNew] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wQueryForAlert] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wNextStep] [int] NULL
) ON [PRIMARY]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treFlowSetLog] ON [dbo].[mFlowSet]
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
        	SELECT RowID, dbo.fnUTC8Now() FROM inserted
            UNION
            (SELECT RowID, dbo.fnUTC8Now() FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId, @sUpdDt
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
ALTER TABLE [dbo].[mFlowSet] ADD CONSTRAINT [PK__mFlowSet__FFEE74516FD8CF80] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'Show New Record Button', 'SCHEMA', N'dbo', 'TABLE', N'mFlowSet', 'COLUMN', N'wCanNew'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Check for display in Flow', 'SCHEMA', N'dbo', 'TABLE', N'mFlowSet', 'COLUMN', N'wCheckField'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Match then display', 'SCHEMA', N'dbo', 'TABLE', N'mFlowSet', 'COLUMN', N'wCheckValue'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Model for display', 'SCHEMA', N'dbo', 'TABLE', N'mFlowSet', 'COLUMN', N'wDisplayModel'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Param for Query', 'SCHEMA', N'dbo', 'TABLE', N'mFlowSet', 'COLUMN', N'wParamField'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Dll for ParamIn', 'SCHEMA', N'dbo', 'TABLE', N'mFlowSet', 'COLUMN', N'wParamInDllName'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Field for ParamIn', 'SCHEMA', N'dbo', 'TABLE', N'mFlowSet', 'COLUMN', N'wParamInField'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Model for ParamIn', 'SCHEMA', N'dbo', 'TABLE', N'mFlowSet', 'COLUMN', N'wParamInModel'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Load data in Flow', 'SCHEMA', N'dbo', 'TABLE', N'mFlowSet', 'COLUMN', N'wQuery'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Query For Alert', 'SCHEMA', N'dbo', 'TABLE', N'mFlowSet', 'COLUMN', N'wQueryForAlert'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Load Data For new Record', 'SCHEMA', N'dbo', 'TABLE', N'mFlowSet', 'COLUMN', N'wQueryForNew'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Value for Query', 'SCHEMA', N'dbo', 'TABLE', N'mFlowSet', 'COLUMN', N'wValueField'
GO
