CREATE TABLE [dbo].[mCountry]
(
[RowID] [bigint] NOT NULL,
[wCountryCode] [char] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wEName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDialCode] [int] NULL,
[wSeqNo] [int] NOT NULL CONSTRAINT [DF_mCountry_wSeqNo] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mCountry] ADD CONSTRAINT [PK__mCountry__FFEE745199B880BB] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
