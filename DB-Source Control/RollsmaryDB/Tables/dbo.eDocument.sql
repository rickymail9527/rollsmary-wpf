CREATE TABLE [dbo].[eDocument]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRefTable] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRefRID] [bigint] NOT NULL,
[wDocName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDocExt] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCategory] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDesc] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eDocument__wStat__5D826D4F] DEFAULT ('A'),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eDocument__wUpdD__5E769188] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eDocument] ADD CONSTRAINT [PK__eDocumen__FFEE7451959B49DB] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'PHOTO/DOC', 'SCHEMA', N'dbo', 'TABLE', N'eDocument', 'COLUMN', N'wCategory'
GO
EXEC sp_addextendedproperty N'MS_Description', N'mAgent/mCustomer/eOperateTranDtl/eBPlayDtl', 'SCHEMA', N'dbo', 'TABLE', N'eDocument', 'COLUMN', N'wRefTable'
GO
EXEC sp_addextendedproperty N'MS_Description', N'VISA/PASSPORT/SIGNATURE/APPFORM/DOC', 'SCHEMA', N'dbo', 'TABLE', N'eDocument', 'COLUMN', N'wType'
GO
