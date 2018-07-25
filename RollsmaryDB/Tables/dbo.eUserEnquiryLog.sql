CREATE TABLE [dbo].[eUserEnquiryLog]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wRecordType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wComputerName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPage] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPageName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAction] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wImgType] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCompNo] [int] NULL,
[wUserRID] [bigint] NULL,
[wDateTime] [datetime2] NULL,
[wMacAddress] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wActionDesc] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eUserEnquiryLog] ADD CONSTRAINT [PK_eUserEnquiryLog] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eUserEnquiryLog01] ON [dbo].[eUserEnquiryLog] ([wAgentCodeIn], [wUserRID], [wDateTime]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eUserEnquiryLog02] ON [dbo].[eUserEnquiryLog] ([wDateTime] DESC) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eUserEnquiryLog03] ON [dbo].[eUserEnquiryLog] ([wPage], [wPageName], [wDateTime]) INCLUDE ([RowID], [wAgentCodeIn], [wCompNo], [wUserRID]) ON [PRIMARY]
GO
