CREATE TABLE [dbo].[CreditStageSnapshot]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[RecDate] [date] NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditStageSnapshot_RefNo] DEFAULT (''),
[RecType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditStageSnapshot_RecType] DEFAULT (''),
[StageCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_CreditStageSnapshot_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[CreditStageSnapshot] ADD CONSTRAINT [PK_CreditStageSnapshot] PRIMARY KEY CLUSTERED  ([RowID])
GO
CREATE NONCLUSTERED INDEX [CreditStageSnapshot_idx01] ON [dbo].[CreditStageSnapshot] ([RecDate], [RecType]) INCLUDE ([AgentCodeIn], [RefNo])
GO
