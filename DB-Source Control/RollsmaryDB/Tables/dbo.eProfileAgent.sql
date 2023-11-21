CREATE TABLE [dbo].[eProfileAgent]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsMthEndSet] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eProfileAgent_wIsMthEndSet] DEFAULT ('N'),
[wIsSettleInstantSet] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eProfileAgent_wIsSettleInstantSet] DEFAULT ('N'),
[wIsPointSet] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eProfileAgent_wIsPointSet] DEFAULT ('N'),
[wIsBPlaySet] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eProfileAgent_wIsBPlaySet] DEFAULT ('N'),
[wIsPenaltySet] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eProfileAgent_wIsPenaltySet] DEFAULT ('N'),
[wIsOthersSet] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eProfileAgent_wIsOthersSet] DEFAULT ('N'),
[wCreateDt] [datetime2] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eProfileAgent] ADD CONSTRAINT [PK_eProfileAgent] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
