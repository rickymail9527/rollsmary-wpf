CREATE TABLE [dbo].[eIVRSuccess]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_eIVRSuccess_wUpdBy] DEFAULT ((0))
)
GO
ALTER TABLE [dbo].[eIVRSuccess] ADD CONSTRAINT [PK_eIVRSuccess] PRIMARY KEY CLUSTERED ([RowID])
GO
