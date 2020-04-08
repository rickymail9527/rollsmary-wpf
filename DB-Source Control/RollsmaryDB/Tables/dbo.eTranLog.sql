CREATE TABLE [dbo].[eTranLog]
(
[RowID] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRecRid] [bigint] NULL CONSTRAINT [DF__tmp_ms_xx__wRecR__1022FBB5] DEFAULT ((0)),
[wDataCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLogDesc] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOperation] [smallint] NOT NULL,
[wStatus] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__tmp_ms_xx__wStat__11171FEE] DEFAULT (''),
[wRemark] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__tmp_ms_xx__wRema__120B4427] DEFAULT (''),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eTranLog__wUpdDt__23942C2E] DEFAULT ([dbo].[fnUTC8Now]()),
[wAuthBy] [bigint] NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eTranLog] ADD CONSTRAINT [PK_eTranLog] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eTranLog01] ON [dbo].[eTranLog] ([wDataCode], [wAgentCodeIn], [wCurDateTime]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
