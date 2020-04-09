CREATE TABLE [dbo].[PitGamingInfo]
(
[RowID] [bigint] NOT NULL,
[AdmissionID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[RecType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Amount] [numeric] (18, 4) NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[PitGamingInfo] ADD CONSTRAINT [PK_PitGamingInfo] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
