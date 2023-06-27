CREATE TABLE [dbo].[SupremeAgentPermission]
(
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAgentPermission_AgentCodeIn] DEFAULT (''),
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAgentPermission_DialCode] DEFAULT (''),
[Tel] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAgentPermission_Tel] DEFAULT (''),
[FunctionCode] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAgentPermission_FunctionCode] DEFAULT (''),
[RecType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAgentPermission_RecType] DEFAULT ('AGENT'),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_SupremeAgentPermission_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremeAgentPermission_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_SupremeAgentPermission_UpdBy] DEFAULT ((1000000000)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_SupremeAgentPermission_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treSupremeAgentPermission] ON [dbo].[SupremeAgentPermission]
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
			@sDialCode			VARCHAR(5),
			@sTel				VARCHAR(50),
			@sFunctionCode		VARCHAR(100),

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
        	SELECT AgentCodeIn, DialCode, Tel, FunctionCode , UpdBy, UpdDT FROM inserted
            UNION
            (SELECT AgentCodeIn, DialCode, Tel, FunctionCode , UpdBy, UpdDT FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sAgentCodeIn, @sDialCode, @sTel, @sFunctionCode, @sUpdBy , @sUpdDt
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE AgentCodeIn = @sAgentCodeIn AND DialCode = @sDialCode AND Tel = @sTel AND FunctionCode = @sFunctionCode FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE AgentCodeIn = @sAgentCodeIn AND DialCode = @sDialCode AND Tel = @sTel AND FunctionCode = @sFunctionCode FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sAgentCodeIn, @sDialCode, @sTel, @sFunctionCode, @sUpdBy , @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
ALTER TABLE [dbo].[SupremeAgentPermission] ADD CONSTRAINT [PK_SupremeAgentPermission] PRIMARY KEY CLUSTERED ([AgentCodeIn], [DialCode], [Tel], [FunctionCode], [RecType])
GO
