CREATE TABLE [dbo].[mProfileAgent_RegionSet]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wSetType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRegionGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGroupName] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLocSeq] [int] NULL,
[wLocGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCodeShow] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCodeAvailable] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mProfileAgent_LocSet_wStatus] DEFAULT ('A'),
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mProfileAgent_RegionSet] ADD CONSTRAINT [PK_ProfileAgent_LocSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
