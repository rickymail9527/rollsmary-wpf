CREATE TABLE [dbo].[CustomerMemberClub]
(
[CustomerRID] [bigint] NOT NULL,
[MemberClubCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustomerMemberClub_MemberClubCode] DEFAULT (''),
[MemberCodeID] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustomerMemberClub_MemberCodeID] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustomerMemberClub_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CustomerMemberClub_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[CustomerMemberClub] ADD CONSTRAINT [PK_CustomerMemberClub] PRIMARY KEY CLUSTERED  ([CustomerRID], [MemberClubCode]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'暫時睇mLookUp既MEMBERSHIP_CLUB', 'SCHEMA', N'dbo', 'TABLE', N'CustomerMemberClub', 'COLUMN', N'MemberClubCode'
GO
EXEC sp_addextendedproperty N'MS_Description', N'A / T', 'SCHEMA', N'dbo', 'TABLE', N'CustomerMemberClub', 'COLUMN', N'RecStatus'
GO
