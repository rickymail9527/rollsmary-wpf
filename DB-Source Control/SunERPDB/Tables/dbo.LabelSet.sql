CREATE TABLE [dbo].[LabelSet]
(
[LabelCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[SeqNo] [int] NOT NULL,
[BackgroundColor] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[FontColor] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[SPName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__LabelSet__SPName__43C463C4] DEFAULT (''),
[RecType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__LabelSet__RecTyp__44B887FD] DEFAULT (''),
[TableTrigger] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_LabelSet_TableTrigger] DEFAULT (''),
[DayEndRecal] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_LabelSet_DayEndRecal] DEFAULT ('N')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[LabelSet] ADD CONSTRAINT [PK__LabelSet__3126039794E90C46] PRIMARY KEY CLUSTERED  ([LabelCode]) ON [OLTP_DFG]
GO
