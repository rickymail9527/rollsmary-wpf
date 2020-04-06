CREATE TABLE [dbo].[FilterSet]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[FilterCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[SeqNo] [int] NOT NULL,
[ParamData] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ParamType] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[DataType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[FilterDesc] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[DisplayName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FilterSet_RecStatus] DEFAULT ('A'),
[RefSource] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RefSourceCode] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[HasAllOption] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CanNegative] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FilterSet_CanNegative] DEFAULT ('N'),
[HasCustomOption] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[IsAdvanced] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[FilterSet] ADD CONSTRAINT [PK__FilterSe__FFEE745127B42290] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
