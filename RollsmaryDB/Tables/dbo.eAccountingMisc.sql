CREATE TABLE [dbo].[eAccountingMisc]
(
[RowID] [bigint] NOT NULL,
[wAccountingMiscItemRid] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRollType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAccountingMisc_wRollType] DEFAULT (''),
[wAmt] [numeric] (18, 6) NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAccountingMisc_wStatus] DEFAULT ('A'),
[wCrtBy] [bigint] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wUpdby] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eAccountingMisc] ADD CONSTRAINT [PK_eAccountingMisc] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
