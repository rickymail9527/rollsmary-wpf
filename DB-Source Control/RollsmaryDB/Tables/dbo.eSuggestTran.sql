CREATE TABLE [dbo].[eSuggestTran]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLocation] [nvarchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurDateTime] [datetime2] NULL CONSTRAINT [DF__eSuggestT__wCurD__3BB76530] DEFAULT ([dbo].[fnUTC8Now]()),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eSuggestT__wUpdD__3CAB8969] DEFAULT ([dbo].[fnUTC8Now]()),
[wCustFeature] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUserLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eSuggestTran] ADD CONSTRAINT [PK_eSuggestTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [idx_eSuggestTran_Grp1] ON [dbo].[eSuggestTran] ([wCompNo], [wCageCodeIn], [wLocation], [wAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
