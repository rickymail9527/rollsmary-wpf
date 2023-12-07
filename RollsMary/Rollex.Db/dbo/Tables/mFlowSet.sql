CREATE TABLE [dbo].[mFlowSet] (
    [RowID]           INT            IDENTITY (1, 1) NOT NULL,
    [wFlowCd]         VARCHAR (40)   NOT NULL,
    [wSeq]            INT            NOT NULL,
    [wFunctionCd]     VARCHAR (40)   NOT NULL,
    [wCheckField]     VARCHAR (40)   NULL,
    [wCheckValue]     VARCHAR (20)   NULL,
    [wQuery]          VARCHAR (1000) NULL,
    [wDisplayModel]   VARCHAR (100)  NULL,
    [wParamField]     VARCHAR (200)  NOT NULL,
    [wValueField]     VARCHAR (200)  NOT NULL,
    [wCanNew]         CHAR (1)       CONSTRAINT [DF__mFlowSet__wCanNe__7F634F5E] DEFAULT ('N') NOT NULL,
    [wParamInModel]   VARCHAR (100)  NULL,
    [wParamInField]   VARCHAR (500)  NULL,
    [wParamInDllName] VARCHAR (50)   NULL,
    [wQueryForNew]    VARCHAR (5000) NULL,
    [wQueryForAlert]  VARCHAR (1000) NULL,
    [wNextStep]       INT            NULL,
    CONSTRAINT [PK__mFlowSet__FFEE74516FD8CF80] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




















GO

GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Value for Query', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mFlowSet', @level2type = N'COLUMN', @level2name = N'wValueField';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Load Data For new Record', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mFlowSet', @level2type = N'COLUMN', @level2name = N'wQueryForNew';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Query For Alert', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mFlowSet', @level2type = N'COLUMN', @level2name = N'wQueryForAlert';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Load data in Flow', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mFlowSet', @level2type = N'COLUMN', @level2name = N'wQuery';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Model for ParamIn', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mFlowSet', @level2type = N'COLUMN', @level2name = N'wParamInModel';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Field for ParamIn', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mFlowSet', @level2type = N'COLUMN', @level2name = N'wParamInField';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Dll for ParamIn', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mFlowSet', @level2type = N'COLUMN', @level2name = N'wParamInDllName';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Param for Query', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mFlowSet', @level2type = N'COLUMN', @level2name = N'wParamField';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Model for display', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mFlowSet', @level2type = N'COLUMN', @level2name = N'wDisplayModel';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Match then display', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mFlowSet', @level2type = N'COLUMN', @level2name = N'wCheckValue';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Check for display in Flow', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mFlowSet', @level2type = N'COLUMN', @level2name = N'wCheckField';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Show New Record Button', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mFlowSet', @level2type = N'COLUMN', @level2name = N'wCanNew';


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