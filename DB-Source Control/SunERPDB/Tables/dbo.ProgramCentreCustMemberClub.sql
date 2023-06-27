CREATE TABLE [dbo].[ProgramCentreCustMemberClub]
(
[RowID] [bigint] NOT NULL,
[ProgramCentreRID] [bigint] NOT NULL,
[MemberClubCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[MemberCodeID] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_ProgramCentreCustMemberClub_UpdDT] DEFAULT ([dbo].[fnUTC8Now]()),
[Remark] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ProgramCentreCustMemberClub_Remark] DEFAULT ('')
)
GO
