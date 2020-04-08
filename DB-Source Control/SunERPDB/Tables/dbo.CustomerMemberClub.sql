CREATE TABLE [dbo].[CustomerMemberClub]
(
[CustomerRID] [bigint] NOT NULL,
[MemberCodeID] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustomerMemberClub_MemberCodeID] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustomerMemberClub_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CustomerMemberClub_UpdDT] DEFAULT ([dbo].[fnUTC8Now]()),
[MemberClubCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustomerMemberClub_MemberClubCode] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[CustomerMemberClub] ADD CONSTRAINT [PK_CustomerMemberClub] PRIMARY KEY CLUSTERED  ([CustomerRID], [MemberClubCode]) ON [OLTP_DFG]
GO
