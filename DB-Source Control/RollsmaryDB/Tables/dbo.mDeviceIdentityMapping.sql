CREATE TABLE [dbo].[mDeviceIdentityMapping]
(
[RowID] [bigint] NOT NULL,
[wType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDeviceID] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIdentity] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mDeviceIdentityMapping] ADD CONSTRAINT [PK_mDeviceIdentityMapping] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
