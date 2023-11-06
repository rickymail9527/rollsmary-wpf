CREATE TABLE [dbo].[SupremePermission]
(
[FunctionCode] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremePermission_FunctionCode] DEFAULT (''),
[FeatureName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Table_1_IsMaintenance] DEFAULT (''),
[SeqNo] [int] NOT NULL CONSTRAINT [DF_SupremePermission_SeqNo] DEFAULT ((0)),
[IsDefaultPermission] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremePermission_IsDefaultPermission] DEFAULT ('N'),
[IsDefaultAuthPermission] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremePermission_IsDefaultAuthPermission] DEFAULT ('N'),
[IsAgentUsed] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[IsAgentShortCutConfig] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[IsAgentAlwaysShow] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremePermission_IsAgentAlwaysShow] DEFAULT ('N'),
[IsAdminConfig] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremePermission_IsAdminConfig] DEFAULT ('N'),
[IsAgentConfig] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremePermission_IsAgentConfig] DEFAULT ('N'),
[IsGamblerConfig] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremePermission_IsGamblerConfig] DEFAULT ('N'),
[IsReferrerConfig] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[IsAdminUsed] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_SupremePermission_IsAdminUsed] DEFAULT ('N')
)
GO
ALTER TABLE [dbo].[SupremePermission] ADD CONSTRAINT [PK_SupremePermission] PRIMARY KEY CLUSTERED ([FunctionCode])
GO
