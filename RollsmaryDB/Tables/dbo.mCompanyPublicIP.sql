CREATE TABLE [dbo].[mCompanyPublicIP]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [bigint] NOT NULL,
[wSitePublicIP] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mCompanyPublicIP] ADD CONSTRAINT [PK_mCompanyPublicIP] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
