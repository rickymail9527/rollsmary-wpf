CREATE TABLE [dbo].[SMSQueProcs]
(
[RowID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL,
[SMSType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ReferRID] [bigint] NOT NULL,
[UUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[JsonRequest] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[JsonContent] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__SMSQueProcs__Status] DEFAULT ('O'),
[CrtDT] [datetime2] NOT NULL CONSTRAINT [DF__SMSQueProcs__CrtDt] DEFAULT ([dbo].[fnUTC8Now]()),
[CrtBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[Response] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Priority] [int] NOT NULL CONSTRAINT [DF__SMSQueProcs__Priority] DEFAULT ((5)),
[ActionDT] [datetime2] NOT NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[SMSQueProcs] ADD CONSTRAINT [PK__SMSQueProcs] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'Related to FlowSet''s SMSType', 'SCHEMA', N'dbo', 'TABLE', N'SMSQueProcs', 'COLUMN', N'SMSType'
GO
