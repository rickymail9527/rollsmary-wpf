CREATE TABLE [dbo].[mCustomerMemberClub]
(
[RowID] [bigint] NOT NULL,
[wMemberClubRID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCustomerRID] [bigint] NOT NULL,
[wMemberClubID] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mCustomerMemberClub] ADD CONSTRAINT [PK_mCustomerMemberClub] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
