CREATE TABLE [dbo].[mFlowSet]
(
[RowID] [int] NOT NULL IDENTITY(1, 1),
[wFlowCd] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeq] [int] NOT NULL,
[wFunctionCd] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCheckField] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCheckValue] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wQuery] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDisplayModel] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wParamField] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wValueField] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCanNew] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mFlowSet__wCanNe__22227BB6] DEFAULT ('N'),
[wParamInModel] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wParamInField] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wParamInDllName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wQueryForNew] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wQueryForAlert] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wNextStep] [int] NULL
) ON [OLTP_DFG]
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
ALTER TABLE [dbo].[mFlowSet] ADD CONSTRAINT [PK__mFlowSet__FFEE745110411CA2] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
