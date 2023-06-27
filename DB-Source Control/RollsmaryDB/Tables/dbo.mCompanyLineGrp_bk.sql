CREATE TABLE [dbo].[mCompanyLineGrp_bk]
(
[RowID] [int] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCompanyLineGrp_bk_wCageCodeIn] DEFAULT (''),
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wEffectYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wExpireYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleExcludeLineGrp] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleSetCopyTo] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wInstantComm] [numeric] (18, 4) NULL CONSTRAINT [DF__mCompanyL_bk__wInst__0] DEFAULT ((0)),
[wHaveCounter] [smallint] NULL CONSTRAINT [DF__mCompanyL_bk__wHave__0] DEFAULT ((0)),
[wCounterExcludeLineGrp] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSwitchSiteTo] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLineGrpCompCName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPlaceExcludeLineGrp] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLineGrpCompEName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsTelbSite] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompCName_IOU] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCompanyLineGrp_bk_wCompCName_IOU] DEFAULT (''),
[wCompCName_Agent] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT (''),
[wIsExternalLineGrp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCompanyLineGrp_bk_wIsExternalLineGrp] DEFAULT ('N')
)
GO
ALTER TABLE [dbo].[mCompanyLineGrp_bk] ADD CONSTRAINT [PK__mCompanyLineGrp_bk] PRIMARY KEY CLUSTERED ([RowID])
GO
