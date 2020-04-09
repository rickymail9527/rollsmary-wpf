CREATE TABLE [dbo].[FunctionFilter]
(
[RowID] [bigint] NOT NULL,
[FunctionCd] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF__FunctionF__CrtTi__2CE0FE6C] DEFAULT ([dbo].[fnUTC8Now]()),
[LineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[DeptCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[SeqNo] [int] NOT NULL,
[FilterName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[FilterJson] [nvarchar] (3000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF__FunctionF__UpdDT__2DD522A5] DEFAULT ([dbo].[fnUTC8Now]()),
[IsGenTag] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FunctionFilter_IsGenTag] DEFAULT ('Y')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[FunctionFilter] ADD CONSTRAINT [PK__Function__FFEE7451CB83EE2F] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
