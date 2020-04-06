CREATE TABLE [dbo].[AgentWynnPointSpecialSet]
(
[RowID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL CONSTRAINT [DF_AgentWynnPointSpecialSet_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentWynnPointSpecialSet_CageCodeIn] DEFAULT (''),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentWynnPointSpecialSet_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[CrtBy] [bigint] NOT NULL CONSTRAINT [DF_AgentWynnPointSpecialSet_CrtBy] DEFAULT ((0)),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentWynnPointSpecialSet_AgentCodeIn] DEFAULT (''),
[RecStatus] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentWynnPointSpecialSet_RecStatus] DEFAULT (''),
[EffectYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentWynnPointSpecialSet_EffectYearMth] DEFAULT (''),
[ExpiredYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentWynnPointSpecialSet_ExpiredYearMth] DEFAULT (''),
[Remark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentWynnPointSpecialSet_Remark] DEFAULT (''),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_AgentWynnPointSpecialSet_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_AgentWynnPointSpecialSet_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[treAgentWynnPointSpecialSet_Label] ON [dbo].[AgentWynnPointSpecialSet]
WITH EXECUTE AS CALLER
AFTER INSERT, UPDATE, DELETE
AS 
BEGIN
	SET NOCOUNT ON;
	DECLARE @sContext_info varbinary(128) = CONTEXT_INFO()

	IF @sContext_info is null or cast(@sContext_info as varchar(128)) <> N'skipTableLog' BEGIN
		DECLARE @sAgentCodeIn	VARCHAR(14),
				@sRowID         BIGINT,
				@sUpdBy         BIGINT = 0,
				@sCompNo        INT = 10,
				@sSpParam	    VARCHAR(2000)

		-- Insert statements for trigger here
		SELECT 
		@sAgentCodeIn = i.AgentCodeIn,
		@sCompNo = i.CompNo,
		@sUpdBy = i.UpdBy
		FROM Inserted i


		IF @sAgentCodeIn <> '' BEGIN
			SET @sSpParam = '@pAgentCodeIn = '''+ @sAgentCodeIn +'''' +
							',@pIsUpdate = ''Y''' +
							',@pErrCode=@pErrCode OUTPUT' + 
							',@pErrMsg=@pErrMsg OUTPUT' 

			EXEC RollsMary.spa.GetRowId @sCompNo, 'eQueProcs', @sRowID OUTPUT

			INSERT INTO RollsMary.dbo.eQueProcs
			(
			    RowID,
			    wCompNo,
			    wProcsType,
			    wSpName,
			    wSpParam,
			    wStatus,
			    wCrtDt,
			    wCrtBy,
			    wUpdDt,
			    wUpdBy,
			    wResponse,
			    wPriority
			)
			VALUES
			(   @sRowID,             -- RowID - bigint
			    @sCompNo,             -- wCompNo - int
			    'SETAGENTLABEL_AGENTWYNNPOINTSPECIAL',            -- wProcsType - varchar(50)
			    'SUNERP.util.SetAgentLabel_AGENTWYNNPOINTSPECIAL',            -- wSpName - varchar(50)
			    @sSpParam,           -- wSpParam - nvarchar(max)
			    'O',            -- wStatus - varchar(1)
			    SYSDATETIME(), -- wCrtDt - datetime2(7)
			    @sUpdBy,             -- wCrtBy - bigint
			    SYSDATETIME(), -- wUpdDt - datetime2(7)
			    @sUpdBy,             -- wUpdBy - bigint
			    N'',           -- wResponse - nvarchar(max)
			    5              -- wPriority - int
			 )

		END
		
	END
END
GO
ALTER TABLE [dbo].[AgentWynnPointSpecialSet] ADD CONSTRAINT [PK_AgentWynnPointSpecialSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'一個Agent只允許一條ACTIVE 的Record, RecStatus=失效/取消 時， 可以再新增', 'SCHEMA', N'dbo', 'TABLE', N'AgentWynnPointSpecialSet', 'COLUMN', N'AgentCodeIn'
GO
EXEC sp_addextendedproperty N'MS_Description', N'經手人', 'SCHEMA', N'dbo', 'TABLE', N'AgentWynnPointSpecialSet', 'COLUMN', N'CrtBy'
GO
EXEC sp_addextendedproperty N'MS_Description', N'根據CrtTimestamp取得取得當前的生效年月，增加生效和過期月份是爲了方便Filter', 'SCHEMA', N'dbo', 'TABLE', N'AgentWynnPointSpecialSet', 'COLUMN', N'EffectYearMth'
GO
EXEC sp_addextendedproperty N'MS_Description', N'失效或取消時才有過期年月', 'SCHEMA', N'dbo', 'TABLE', N'AgentWynnPointSpecialSet', 'COLUMN', N'ExpiredYearMth'
GO
EXEC sp_addextendedproperty N'MS_Description', N'RecStatus： 有效/失效/取消  ACTIVE/EXPIRED/CANCEL				', 'SCHEMA', N'dbo', 'TABLE', N'AgentWynnPointSpecialSet', 'COLUMN', N'RecStatus'
GO
EXEC sp_addextendedproperty N'MS_Description', N'備註', 'SCHEMA', N'dbo', 'TABLE', N'AgentWynnPointSpecialSet', 'COLUMN', N'Remark'
GO
EXEC sp_addextendedproperty N'MS_Description', N'更新的經手人', 'SCHEMA', N'dbo', 'TABLE', N'AgentWynnPointSpecialSet', 'COLUMN', N'UpdBy'
GO
