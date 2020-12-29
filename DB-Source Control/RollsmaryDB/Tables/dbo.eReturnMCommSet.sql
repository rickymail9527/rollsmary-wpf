CREATE TABLE [dbo].[eReturnMCommSet]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRole] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eReturnMCommSet_wRole] DEFAULT (''),
[wCommRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eReturnMCommSet_wCommRate] DEFAULT ((0)),
[wStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eReturnMCommSet_wStatus] DEFAULT ('A'),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wGroupID] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eReturnMC__wGrou__0833FA41] DEFAULT (''),
[wKPIType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eReturnMC__wKPIT__09281E7A] DEFAULT (''),
[wTeamRid] [bigint] NOT NULL CONSTRAINT [DF_eReturnMCommSet_wTeamRid] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eReturnMCommSet] ADD CONSTRAINT [PK_eReturnMCommSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eReturnMCommSet01] ON [dbo].[eReturnMCommSet] ([wYearMth], [wRole], [wStatus]) INCLUDE ([wCommRate]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
