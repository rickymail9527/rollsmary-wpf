CREATE TABLE [dbo].[mSysTable]
(
[RowID] [int] NOT NULL IDENTITY(1, 1),
[wItemCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mSysTable__wItem__20ACD28B] DEFAULT (''),
[wDesc] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mSysTable__wDesc__21A0F6C4] DEFAULT (''),
[wValue] [nvarchar] (3000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mSysTable__wValu__22951AFD] DEFAULT (''),
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mSysTable__wType__23893F36] DEFAULT (''),
[wCompNo] [int] NULL CONSTRAINT [DF__mSysTable__wComp__247D636F] DEFAULT ((0)),
[wIsEditByUser] [smallint] NULL CONSTRAINT [DF__mSysTable__wIsEd__257187A8] DEFAULT ((1)),
[wLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mSysTable__wLoca__2665ABE1] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mSysTable] ADD CONSTRAINT [PK__mSysTable__797309D9] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
