CREATE TABLE [dbo].[eSettleItemSetLevelVersionDtl]
(
[RowID] [bigint] NOT NULL,
[wSettleItemSetVersionRid] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLvlAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentLevel] [int] NOT NULL,
[wType] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsShareGrp] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleItemSetLevelVersionDtl_wIsShareGrp] DEFAULT ('N'),
[wShareLevel] [int] NULL CONSTRAINT [DF_eSettleItemSetLevelVersionDtl_wShareLevel] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eSettleItemSetLevelVersionDtl] ADD CONSTRAINT [PK_eSettleItemSetLevelVersionDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
