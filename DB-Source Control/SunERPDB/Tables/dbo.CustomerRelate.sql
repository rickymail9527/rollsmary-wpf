CREATE TABLE [dbo].[CustomerRelate]
(
[CustomerRID] [bigint] NOT NULL CONSTRAINT [DF_CustomerRelate_wCustomerRID] DEFAULT ((0)),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustomerRelate_AgentCodeIn] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustomerRelate_Status] DEFAULT (''),
[RecType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustomerRelate_RecType] DEFAULT (''),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CustomerRelate_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CustomerRelate_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treCustomerRelate] ON [dbo].[CustomerRelate]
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
			@sCustomerRID		BIGINT,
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
        	SELECT CustomerRID, 0, '', AgentCodeIn, UpdBy, UpdDt FROM inserted
            UNION
            (SELECT CustomerRID, 0, '', AgentCodeIn, UpdBy, UpdDt FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sCustomerRID, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE CustomerRID = @sCustomerRID AND AgentCodeIn = @sAgentCodeIn FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE CustomerRID = @sCustomerRID AND AgentCodeIn = @sAgentCodeIn FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sCustomerRID, @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sUpdBy, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
ALTER TABLE [dbo].[CustomerRelate] ADD CONSTRAINT [PK_CustomerRelate] PRIMARY KEY CLUSTERED ([CustomerRID], [AgentCodeIn], [RecType])
GO
CREATE NONCLUSTERED INDEX [CustomerRelate_idx01] ON [dbo].[CustomerRelate] ([AgentCodeIn], [RecStatus])
GO
