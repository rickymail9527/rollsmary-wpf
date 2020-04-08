CREATE TABLE [dbo].[mUsrLog]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wUserRID] [bigint] NOT NULL,
[wPass] [varchar] (64) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wActionCode] [varchar] (64) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mUsrLog__wUpdDt__11CA81AE] DEFAULT ([dbo].[fnUTC8Now]()),
[wUpdBy] [bigint] NULL,
[wStaffCardActionCode] [varchar] (64) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mUsrLog] ADD CONSTRAINT [PK_mUsrLog] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_mUsrLog01] ON [dbo].[mUsrLog] ([wActionCode]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
