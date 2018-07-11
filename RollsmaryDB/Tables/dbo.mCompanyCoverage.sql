CREATE TABLE [dbo].[mCompanyCoverage]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRadius] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_mCompanyCoverage_wRadius] DEFAULT ((0)),
[wLatitude] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_mCompanyCoverage_wLatitude] DEFAULT ((0)),
[wLongitude] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_mCompanyCoverage_wLongitude] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mCompanyCoverage] ADD CONSTRAINT [PK_mCompanyCoverage] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'', 'SCHEMA', N'dbo', 'TABLE', N'mCompanyCoverage', 'COLUMN', N'wRadius'
GO
