CREATE TABLE [dbo].[mCompanyLineGrpSet]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL CONSTRAINT [DF_mCompanyLineGrpSet_wCompNo] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCompanyLineGrpSet_wCageCodeIn] DEFAULT (''),
[wType] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCompanyLineGrpSet_wType] DEFAULT (''),
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCompanyLineGrpSet_wLineGrp] DEFAULT (''),
[wGroupID] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCompanyLineGrpSet_wGroupID] DEFAULT (''),
[wEffectYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCompanyLineGrpSet_wEffectYearMth] DEFAULT (''),
[wExpireYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mCompanyLineGrpSet_wExpireYearMth] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mCompanyLineGrpSet] ADD CONSTRAINT [PK_mCompanyLineGrpSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
