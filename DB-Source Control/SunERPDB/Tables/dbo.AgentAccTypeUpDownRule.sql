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
EXEC sp_addextendedproperty N'MS_Description', N'類別,N01, G01~G06, S01,S02', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeUpDownRule', 'COLUMN', N'AccountType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'層級日期保留期,wLevelDate增加月份', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeUpDownRule', 'COLUMN', N'LevelDateAddMonth'
GO
EXEC sp_addextendedproperty N'MS_Description', N'欠M不超過', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeUpDownRule', 'COLUMN', N'MarkerNoReturnDay'
GO
EXEC sp_addextendedproperty N'MS_Description', N'會籍日期保留期 wMemberDate增加月份', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeUpDownRule', 'COLUMN', N'MemberDateAddMonth'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Remark', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeUpDownRule', 'COLUMN', N'Remark'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Check月份= 本月+ RollingCheckForwardMonth', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeUpDownRule', 'COLUMN', N'RollingCheckForwardMonth'
GO
EXEC sp_addextendedproperty N'MS_Description', N'轉碼天數, rolling day, 每天那怕轉 10次碼, 也當1次', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeUpDownRule', 'COLUMN', N'RollingDay'
GO
EXEC sp_addextendedproperty N'MS_Description', N'轉碼達到金額', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeUpDownRule', 'COLUMN', N'RollingUpAmt10K'
GO
EXEC sp_addextendedproperty N'MS_Description', N' 戶口AccountType升降級規則', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeUpDownRule', 'COLUMN', N'RowID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'RuleCheck類別
1.RuleGroup: GAMBLERS 玩家
RuleCheckType:CHECKIN 玩家身份開工 / ONE_GAME_ROLLING 單場 / MONTH_ROLLING  月轉碼
2.RuleGroup: AGENT 戶口
RuleCheckType:CHECKIN  代理身份開工 /MONTH_ROLLING_WITH_DOWNLINE 本戶連下經月轉碼  / THIS_MONTH_ROLLING_DAY 本戶當月轉碼天數
3.RuleGroup: SHARE 股東
RuleCheckType: ROLLING_WITH_DOWNLINE_IOU 本戶連下線月轉碼 +欠M', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeUpDownRule', 'COLUMN', N'RuleCheckType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Rule Desc', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeUpDownRule', 'COLUMN', N'RuleDesc'
GO
EXEC sp_addextendedproperty N'MS_Description', N'級別0~6, 0用於沒有中其他規則時的默認', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeUpDownRule', 'COLUMN', N'RuleGade'
GO
EXEC sp_addextendedproperty N'MS_Description', N'規則類型: GAMBLERS 玩家/AGENT 戶口/ SHARE 股東', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeUpDownRule', 'COLUMN', N'RuleGroup'
GO
EXEC sp_addextendedproperty N'MS_Description', N'RuleName', 'SCHEMA', N'dbo', 'TABLE', N'AgentAccTypeUpDownRule', 'COLUMN', N'RuleName'
GO
