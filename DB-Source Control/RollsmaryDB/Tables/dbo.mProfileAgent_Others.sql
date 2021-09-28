CREATE TABLE [dbo].[mProfileAgent_Others]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wItemCode] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wItemDesc] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wItemHint] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mProfileAgent_Others_wItemHint] DEFAULT (''),
[wValueOption] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mProfileAgent_Others_wValueOption] DEFAULT (''),
[wValueDataType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_mProfileAgent_Others_wValueDataType] DEFAULT (''),
[wCreateDt] [datetime2] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wTerminateDt] [datetime2] NULL CONSTRAINT [DF_mProfileAgent_Others_wTerminateDt] DEFAULT ([dbo].[fnUTC8Now]()),
[wUpdBy] [bigint] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mProfileAgent_Others] ADD CONSTRAINT [PK_mProfileAgent_Others] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
