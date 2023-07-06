CREATE TABLE [dbo].[ExcludeUser]
(
[RowID] [bigint] NOT NULL,
[UserRID] [bigint] NOT NULL,
[RecType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[EffectiveDate] [datetime2] NOT NULL,
[ExpiryDate] [datetime2] NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[CrtBy] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL
)
GO
ALTER TABLE [dbo].[ExcludeUser] ADD CONSTRAINT [PK_ExcludeUser] PRIMARY KEY CLUSTERED ([RowID])
GO
