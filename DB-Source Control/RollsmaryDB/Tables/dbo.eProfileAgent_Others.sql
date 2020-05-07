CREATE TABLE [dbo].[eProfileAgent_Others]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wItemCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wItemValue] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eProfileAgent_Others_wItemValue] DEFAULT (''),
[wCreateDt] [datetime2] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wTerminateDt] [datetime2] NULL CONSTRAINT [DF_eProfileAgent_Others_wTerminateDt] DEFAULT ([dbo].[fnUTC8Now]()),
[wUpdBy] [bigint] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eProfileAgent_Others] ADD CONSTRAINT [PK_eProfileAgent_Others] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
