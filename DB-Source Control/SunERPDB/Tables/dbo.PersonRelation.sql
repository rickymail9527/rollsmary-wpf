CREATE TABLE [dbo].[PersonRelation]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[PersonRID] [bigint] NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RelationIdentity] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('A'),
[CrtBy] [bigint] NOT NULL DEFAULT ((0)),
[CrtTimestamp] [datetime2] NOT NULL DEFAULT (getdate()),
[UpdBy] [bigint] NOT NULL DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL DEFAULT (getdate()),
[AuthBy] [bigint] NOT NULL DEFAULT ((0))
) AS EDGE
GO
ALTER TABLE [dbo].[PersonRelation] ADD CONSTRAINT [PK_PersonRelation] PRIMARY KEY CLUSTERED ([RowID])
GO
