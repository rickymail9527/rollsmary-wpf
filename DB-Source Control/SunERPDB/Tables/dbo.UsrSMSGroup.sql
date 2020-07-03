CREATE TABLE [dbo].[UsrSMSGroup]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[CompNo] [int] NOT NULL DEFAULT ((0)),
[SMSGrp] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[SMSType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[FlowType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Description] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Seq] [int] NOT NULL,
[QueryStr] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
)
GO
ALTER TABLE [dbo].[UsrSMSGroup] ADD PRIMARY KEY CLUSTERED  ([RowID])
GO
