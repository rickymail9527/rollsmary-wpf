CREATE TABLE [dbo].[PersonProfileDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[PersonProfileRID] [bigint] NOT NULL,
[Email] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[QQ] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Facebook] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[WeChat] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Whatsapp] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[LineID] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[OtherSocialMedia] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ContactMethod] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[IsNameCardProvided] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Occupation] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[WorkPost] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[BloodType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Marriage] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Mainhand] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PreferenceContact] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Height] [int] NOT NULL,
[Weight] [int] NOT NULL,
[ShoeSize] [int] NOT NULL,
[ClotherSize] [int] NOT NULL,
[Measurements] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Education] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] (2) NOT NULL,
[ExpireDatetime] [datetime2] NULL,
[TerminateDate] [datetime2] NULL
)
GO
ALTER TABLE [dbo].[PersonProfileDtl] ADD CONSTRAINT [PK_PersonProfileDtl] PRIMARY KEY CLUSTERED ([RowID])
GO
