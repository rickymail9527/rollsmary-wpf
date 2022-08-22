CREATE TABLE [dbo].[eTeamTarget]
(
[RowID] [bigint] NOT NULL,
[wDeptRid] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wTeamRid] [bigint] NOT NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTarget] [decimal] (18, 4) NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTeamTarget_wStatus] DEFAULT ('A'),
[wPoint] [int] NOT NULL CONSTRAINT [DF_eTeamTarget_wPoint] DEFAULT ((0)),
[wKPIType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eTeamTarg__wKPIT__22D07FDF] DEFAULT (''),
[wGroupID] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTeamTarget_wGroupID] DEFAULT (''),
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTeamTarget_wAmount] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eTeamTarget] ADD CONSTRAINT [PK_eTeamTarget] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eTeamTarget01] ON [dbo].[eTeamTarget] ([wTeamRid], [wYearMth], [wType], [wStatus], [wKPIType]) ON [OLTP_IFG]
GO
