CREATE TABLE [dbo].[AppTerms]
(
[RowID] [bigint] NOT NULL,
[RecType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[TermsVer] [int] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AppTerms_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AppTerms_RecStatus] DEFAULT ('Y'),
[TermsValue] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AppTerms_TermsValue] DEFAULT (''),
[TermsType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ParentRID] [bigint] NOT NULL CONSTRAINT [DF_AppTerms_ParentRID] DEFAULT ((0)),
[SeqNo] [int] NOT NULL CONSTRAINT [DF_AppTerms_SeqNo] DEFAULT ((0)),
[InnerSeqNo] [int] NOT NULL CONSTRAINT [DF_AppTerms_InnerSeqNo] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[AppTerms] ADD CONSTRAINT [PK_AppTerms] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
