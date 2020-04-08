CREATE TABLE [dbo].[SMSQueProcs]
(
[RowID] [bigint] NOT NULL,
[CompNo] [int] NULL,
[Type] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ReferRid] [bigint] NULL,
[GUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[JsonRequest] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[JsonContent] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Status] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__QueProcs__Stat__1D3212B9] DEFAULT ('O'),
[CrtDt] [datetime2] NULL CONSTRAINT [DF__QueProcs__CrtD__1E2636F2] DEFAULT ([dbo].[fnUTC8Now]()),
[CrtBy] [bigint] NULL,
[UpdDt] [datetime2] NULL,
[UpdBy] [bigint] NULL,
[Response] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Priority] [int] NOT NULL CONSTRAINT [DF__SMSQuePro__Prior__27986258] DEFAULT ((5))
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[SMSQueProcs] ADD CONSTRAINT [PK__QueProc__FFEE745187F9B8F9] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
