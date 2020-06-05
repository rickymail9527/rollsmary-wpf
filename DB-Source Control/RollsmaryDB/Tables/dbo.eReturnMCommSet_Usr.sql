CREATE TABLE [dbo].[eReturnMCommSet_Usr]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUsrRid] [bigint] NOT NULL CONSTRAINT [DF_eReturnMCommSet_Usr_wUsrRid] DEFAULT ((0)),
[wCommRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eReturnMCommSet_Usr_wCommRate] DEFAULT ((0)),
[wStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eReturnMCommSet_Usr_wStatus] DEFAULT ('A'),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eReturnMCommSet_Usr] ADD CONSTRAINT [PK_eReturnMCommSet_Usr] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
