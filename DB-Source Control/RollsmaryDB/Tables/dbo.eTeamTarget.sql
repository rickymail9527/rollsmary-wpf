CREATE TABLE [dbo].[eTeamTarget]
(
[RowID] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wDeptRid] [bigint] NOT NULL,
[wTeamRid] [bigint] NOT NULL,
[wYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGroupID] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTeamTarget_wGroupID] DEFAULT (''),
[wType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTarget] [decimal] (18, 4) NOT NULL,
[wPoint] [int] NOT NULL CONSTRAINT [DF_eTeamTarget_wPoint] DEFAULT ((0)),
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTeamTarget_wAmount] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTeamTarget_wStatus] DEFAULT ('A'),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wKPIType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eTeamTarg__wKPIT__0092D879] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eTeamTarget] ADD CONSTRAINT [PK_eTeamTarget] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eTeamTarget01] ON [dbo].[eTeamTarget] ([wTeamRid], [wYearMth], [wType], [wStatus], [wKPIType]) ON [OLTP_IFG]
GO
