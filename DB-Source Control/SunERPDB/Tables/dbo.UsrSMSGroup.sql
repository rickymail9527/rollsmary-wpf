CREATE TABLE [dbo].[UsrSMSGroup]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[CompNo] [int] NOT NULL CONSTRAINT [DF__UsrSMSGro__CompN__38A457AD] DEFAULT ((0)),
[SMSGrp] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[SMSType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[FlowType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Description] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Seq] [int] NOT NULL,
[QueryStr] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[UsrSMSGroup] ADD CONSTRAINT [PK__UsrSMSGr__FFEE7451F8238905] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
