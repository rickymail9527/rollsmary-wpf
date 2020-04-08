CREATE TABLE [dbo].[AgentAccType]
(
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccType_AgentCodeIn] DEFAULT (''),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentAccType_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AccountType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccType_AccountType] DEFAULT (''),
[MemberDate] [datetime2] NOT NULL CONSTRAINT [DF_AgentAccType_MemberDate] DEFAULT ([dbo].[fnUTC8Now]()),
[LevelDate] [datetime2] NOT NULL CONSTRAINT [DF_AgentAccType_LevelDate] DEFAULT ([dbo].[fnUTC8Now]()),
[RollingMaxDate] [datetime2] NULL CONSTRAINT [DF_AgentAccType_RollingMaxDate] DEFAULT ([dbo].[fnUTC8Now]()),
[UsedRollingStartDt] [datetime2] NULL,
[UsedRollingEndDt] [datetime2] NULL CONSTRAINT [DF_AgentAccType_UsedRollingEndDt] DEFAULT ([dbo].[fnUTC8Now]()),
[RuleGroup] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccType_RuleGroup] DEFAULT (''),
[RuleCheckType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccType_RuleCheckType] DEFAULT (''),
[LastAccountTypeOrg] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccType_LastAccountTypeOrg] DEFAULT (''),
[LastLevelIsFmManual] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccType_LastLevelIsManual] DEFAULT (''),
[LastLevelIsFmManualChangeAcctType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccType_LastLevelIsManualChangeAcctType] DEFAULT (''),
[LastLevelIsFmManualChangeData] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccType_LastLevelIsFmManualChangeData] DEFAULT ('N'),
[LastLevelIsFmManualRecal] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccType_LastLevelIsFromManualRecal] DEFAULT (''),
[UpdAccTypeMemberDt] [datetime2] NOT NULL CONSTRAINT [DF_AgentAccType_UpdAccTypeMemberDt] DEFAULT ([dbo].[fnUTC8Now]()),
[UpdAccTypeLevelDt] [datetime2] NOT NULL CONSTRAINT [DF_AgentAccType_UpdAccTypeLevelDt] DEFAULT ([dbo].[fnUTC8Now]()),
[RollingAmtHKD_Month] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentAccType_RollingAmtHKD_Month] DEFAULT ((0)),
[RollingAmtHKD_Month_ExcludeUsed] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentAccType_RollingAmtHKD_Month_Up] DEFAULT ((0)),
[RollingAmtHKD_OneGame] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentAccType_RollingAmtHKD_OneGame] DEFAULT ((0)),
[OneGameRolling_RollTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccType_OneGameRolling_RollTranNo] DEFAULT (''),
[LastTranV2Rid] [bigint] NOT NULL CONSTRAINT [DF_AgentAccType_LastTranV2Rid] DEFAULT ((0)),
[LastUpdUsedRollingDtTranV2Rid] [bigint] NOT NULL CONSTRAINT [DF_AgentAccType_LastMemberDtTranV2Rid] DEFAULT ((0)),
[LastLevelTranV2Rid] [bigint] NOT NULL CONSTRAINT [DF_AgentAccType_LastLevelTranV2Rid] DEFAULT ((0)),
[LastMemberDtTranV2Rid] [bigint] NOT NULL CONSTRAINT [DF_AgentAccType_LastMemberDtTranV2Rid_1] DEFAULT ((0)),
[LevelUsedLastRollTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccType_LevelUsedLastRollTranNo] DEFAULT (''),
[RollingDay] [int] NOT NULL CONSTRAINT [DF_AgentAccType_RollingDay] DEFAULT ((0)),
[IOUOverDay] [int] NOT NULL CONSTRAINT [DF_AgentAccType_IOUOverDay] DEFAULT ((0)),
[SysRemark] [nvarchar] (1500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccType_SysRemark] DEFAULT (''),
[UpdRecKey] [varchar] (36) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentAccType_UpdRecKey] DEFAULT (''),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_AgentAccType_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_AgentAccType_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treAgentAccType] ON [dbo].[AgentAccType]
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
        	SELECT  AgentCodeIn,  UpdDt FROM inserted
            UNION
            (SELECT AgentCodeIn,  UpdDt  FROM deleted WHERE (@sEventType IN ('d')))
        OPEN curData
        FETCH NEXT FROM curData INTO  @sAgentCodeIn, @sUpdDt
        WHILE (@@FETCH_STATUS = 0) BEGIN
        	
        	IF (@sEventType = 'i' OR @sEventType = 'u')
	        	SET @sContentNew = (SELECT * FROM inserted WHERE AgentCodeIn = @sAgentCodeIn AND @sUpdDt = @sUpdDt   FOR XML AUTO)
            IF (@sEventType = 'd' OR @sEventType = 'u')
	            SET @sContentOld = (SELECT * FROM deleted WHERE AgentCodeIn = @sAgentCodeIn AND @sUpdDt = @sUpdDt FOR XML AUTO)

            EXEC spa.WriteTableLog @sCompNo, @sCageCodeIn, @sAgentCodeIn, @sRowId, @sTableName, @sContentOld, @sContentNew, @sEventType, @sUpdBy, @sUpdDt
	        
            FETCH NEXT FROM curData INTO @sAgentCodeIn, @sUpdDt
        END
        
        CLOSE curData
        DEALLOCATE curData
	END
END
GO
ALTER TABLE [dbo].[AgentAccType] ADD CONSTRAINT [PK_AgentAccType] PRIMARY KEY CLUSTERED  ([AgentCodeIn]) ON [OLTP_DFG]
GO
