CREATE TABLE [dbo].[CreditTeam]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_CreditTeam_RowID] DEFAULT ((0)),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_CreditTeam_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditTeam_RecStatus] DEFAULT ('A'),
[TeamName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditTeam_TeamName] DEFAULT (''),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CreditTeam_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CreditTeam_UpdDT] DEFAULT ([dbo].[fnUTC8Now]()),
[GroupID] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditTeam_GroupID] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[CreditTeam] ADD CONSTRAINT [PK_CreditTeam] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
