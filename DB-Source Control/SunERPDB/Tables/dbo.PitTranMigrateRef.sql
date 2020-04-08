CREATE TABLE [dbo].[PitTranMigrateRef]
(
[CompNo] [int] NOT NULL CONSTRAINT [DF_PitTranMigrateRef_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranMigrateRef_CageCodeIn] DEFAULT (''),
[PitTranRID] [bigint] NOT NULL CONSTRAINT [DF_PitTranMigrateRef_PitTranRID] DEFAULT ((0)),
[CustWinLossRID] [bigint] NOT NULL CONSTRAINT [DF_PitTranMigrateRef_CustWinLossRID] DEFAULT ((0))
) ON [OLTP_DFG]
GO
