CREATE TABLE [dbo].[CreditTeamMember]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_CreditTeamMember_RowID] DEFAULT ((0)),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_CreditTeamMember_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[TeamRID] [bigint] NOT NULL CONSTRAINT [DF_CreditTeamMember_TeamRID] DEFAULT ((0)),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditTeamMember_RecStatus] DEFAULT ('A'),
[UserRID] [bigint] NOT NULL CONSTRAINT [DF_CreditTeamMember_UserRID] DEFAULT ((0)),
[IsLeader] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditTeamMember_IsLeader] DEFAULT ('N'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CreditTeamMember_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CreditTeamMember_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[CreditTeamMember] ADD CONSTRAINT [PK_CreditTeamMember] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
