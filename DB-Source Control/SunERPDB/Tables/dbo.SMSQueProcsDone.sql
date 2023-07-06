CREATE TABLE [dbo].[SMSQueProcsDone]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[CompNo] [int] NOT NULL,
[SMSType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ReferRID] [bigint] NOT NULL,
[UUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[JsonRequest] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[JsonContent] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__SMSQueProcsDone__Status] DEFAULT ('O'),
[CrtDT] [datetime2] NOT NULL CONSTRAINT [DF__SMSQueProcsDone__CrtDt] DEFAULT ([dbo].[fnUTC8Now]()),
[CrtBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[OrigRowID] [bigint] NOT NULL,
[Response] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Priority] [int] NOT NULL,
[ActionDT] [datetime2] NOT NULL,
[FailCount] [int] NOT NULL CONSTRAINT [DF_SMSQueProcsDone_FailCount] DEFAULT ((0))
)
GO
ALTER TABLE [dbo].[SMSQueProcsDone] ADD CONSTRAINT [PK__SMSQueProcsDone] PRIMARY KEY CLUSTERED ([RowID])
GO
