CREATE TABLE [dbo].[PokerAgent]
(
[RowID] [bigint] NOT NULL CONSTRAINT [D_PokerAgent_RowID] DEFAULT ((0)),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PokerNickName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NOT NULL,
[IsActivatePoker] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[IsInsurePoker] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[IsPokerMNotic] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ExcludePokerComm] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PokerShowWinPercent] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ProfilePic] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PreferLang] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ChatID] [varchar] (64) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ChatPW] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ChatToken] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ChatAuth] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[IsActivateAgent] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [D_PokerAgent_IsActivateAgent] DEFAULT ('N'),
[UserId] [varchar] (64) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [D_PokerAgent_UserId] DEFAULT (''),
[Password] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [D_PokerAgent_Password] DEFAULT (''),
[Tel] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL CONSTRAINT [D_PokerAgent_Tel] DEFAULT (''),
[PassportName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NOT NULL CONSTRAINT [D_PokerAgent_PassportName] DEFAULT (''),
[PassportId] [varchar] (64) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [D_PokerAgent_PassportId] DEFAULT (''),
[BirthDate] [date] NOT NULL CONSTRAINT [D_PokerAgent_BirthDate] DEFAULT (getdate()),
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PokerAgent_RecStatus] DEFAULT (''),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_PokerAgent_CrtTimestamp] DEFAULT (getdate())
)
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE TRIGGER [dbo].[trePokerAgent_Label] ON [dbo].[PokerAgent]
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
		@sCompNo = ma.wCompNo,
		@sUpdBy = i.UpdBy
		FROM Inserted i
		INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = i.AgentCodeIn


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
			    'SETAGENTLABEL_POKER',            -- wProcsType - varchar(50)
			    'SUNERP.util.SetAgentLabel_POKER',            -- wSpName - varchar(50)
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
ALTER TABLE [dbo].[PokerAgent] ADD CONSTRAINT [PK_PokerAgent] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_PokerAgent_01] ON [dbo].[PokerAgent] ([AgentCodeIn])
GO
