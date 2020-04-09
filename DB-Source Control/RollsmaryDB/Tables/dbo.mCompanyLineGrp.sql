CREATE TABLE [dbo].[mCompanyLineGrp]
(
[RowID] [int] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL,
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wEffectYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wExpireYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleExcludeLineGrp] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleSetCopyTo] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wInstantComm] [numeric] (18, 4) NULL CONSTRAINT [DF__mCompanyL__wInst__5A1BF0BF] DEFAULT ((0)),
[wHaveCounter] [smallint] NULL CONSTRAINT [DF__mCompanyL__wHave__5B1014F8] DEFAULT ((0)),
[wCounterExcludeLineGrp] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSwitchSiteTo] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLineGrpCompCName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPlaceExcludeLineGrp] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLineGrpCompEName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsTelbSite] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompCName_IOU] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCompanyLineGrp_wCompCName_IOU] DEFAULT (''),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCompanyLineGrp_wCageCodeIn] DEFAULT (''),
[wCompCName_Agent] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mCompanyL__wComp__1E0AFF6B] DEFAULT (''),
[wIsExternalLineGrp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCompanyLineGrp_wIsExternalLineGrp] DEFAULT ('N')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mCompanyLineGrp] ADD CONSTRAINT [PK__mCompanyLineGrp] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_mCompanyLineGrp01] ON [dbo].[mCompanyLineGrp] ([wLineGrp], [wCompNo], [wCageCodeIn]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'[1] - Have Counter, 
[-1] - No Counter but need to login and check agent info, 
[0] - No Counter And no need to login [use to copy 佣金設定Setting],
[-2] - No Counter but belong to other line group', 'SCHEMA', N'dbo', 'TABLE', N'mCompanyLineGrp', 'COLUMN', N'wHaveCounter'
GO
