CREATE TABLE [dbo].[mUsrSMSGroup]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mUsrSMSGr__wComp__2F476CAA] DEFAULT ((0)),
[wSMSGrp] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSMSType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDesc] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSeq] [int] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mUsrSMSGroup] ADD CONSTRAINT [PK__mUsrSMSG__FFEE7451071FABF0] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
