CREATE TABLE [dbo].[AgentAccTypeUpDownRule]
(
[RowID] [int] NOT NULL IDENTITY(1, 1),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentAccTypeUpDownRule_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[RuleName] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeUpDownRule_RuleName] DEFAULT (''),
[RuleGroup] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeUpDownRule_RuleType] DEFAULT (''),
[RuleGade] [int] NOT NULL CONSTRAINT [DF_AgentAccTypeUpDownRule_RuleGade] DEFAULT ((-1)),
[AccountType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeUpDownRule_AccountType] DEFAULT (''),
[RuleCheckType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeUpDownRule_CheckType] DEFAULT (''),
[RollingCheckForwardMonth] [int] NOT NULL CONSTRAINT [DF_AgentAccTypeUpDownRule_RollingCheckForwardMonth] DEFAULT ((0)),
[RollingUpAmt10K] [decimal] (18, 4) NOT NULL CONSTRAINT [DF_AgentAccTypeUpDownRule_RollingUpAmt10K] DEFAULT ((-1)),
[RollingDay] [int] NOT NULL CONSTRAINT [DF_AgentAccTypeUpDownRule_RollingDay] DEFAULT ((-1)),
[MarkerNoReturnDay] [int] NOT NULL CONSTRAINT [DF_AgentAccTypeUpDownRule_MarkerNoReturnDay] DEFAULT ((-1)),
[MemberDateAddMonth] [int] NOT NULL CONSTRAINT [DF_AgentAccTypeUpDownRule_MemberDateAddMonth] DEFAULT ((-1)),
[LevelDateAddMonth] [int] NOT NULL CONSTRAINT [DF_AgentAccTypeUpDownRule_LevelDateAddMonth] DEFAULT ((-1)),
[RuleDesc] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeUpDownRule_RuleDesc] DEFAULT (''),
[Remark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccTypeUpDownRule_Remark] DEFAULT (''),
[UpdDt] [datetime2] NOT NULL CONSTRAINT [DF_AgentAccTypeUpDownRule_UpdDt] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treAgentAccTypeUpDownRule] ON [dbo].[AgentAccTypeUpDownRule]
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
        	SELECT RowID, UpdDt FROM inserted
            UNION
            (SELECT RowID, UpdDt FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO @sRowId,  @sUpdDt
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE RowID = @sRowID FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE RowID = @sRowID FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sRowId,  @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
ALTER TABLE [dbo].[AgentAccTypeUpDownRule] ADD CONSTRAINT [PK_AgentAccTypeUpDownRule] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
