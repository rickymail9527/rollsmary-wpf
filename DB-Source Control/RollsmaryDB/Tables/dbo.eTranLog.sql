CREATE TABLE [dbo].[eTranLog]
(
[RowID] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRecRid] [bigint] NULL CONSTRAINT [DF__eTranLog__wRecRi__6FC1191B] DEFAULT ((0)),
[wDataCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLogDesc] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOperation] [smallint] NOT NULL,
[wStatus] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eTranLog__wStatu__70B53D54] DEFAULT (''),
[wRemark] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eTranLog__wRemar__71A9618D] DEFAULT (''),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eTranLog__wUpdDt__729D85C6] DEFAULT ([dbo].[fnUTC8Now]()),
[wAuthBy] [bigint] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eTranLog] ADD CONSTRAINT [PK_eTranLog] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eTranLog01] ON [dbo].[eTranLog] ([wDataCode], [wAgentCodeIn], [wCurDateTime]) ON [OLTP_IFG]
GO
