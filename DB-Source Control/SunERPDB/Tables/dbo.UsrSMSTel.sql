CREATE TABLE [dbo].[UsrSMSTel]
(
[RowID] [bigint] NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[CustomerRID] [bigint] NULL,
[FlowType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UserLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[DialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tel] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[SMSGrp] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ManageLvlAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Seq] [int] NOT NULL CONSTRAINT [DF_UsrSMSTel_Seq] DEFAULT ((0)),
[CountryCode] [char] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[SunBinding] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_UsrSMSTel_AppBinding] DEFAULT ('N'),
[Lang] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[RefTable] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[RefRID] [bigint] NULL,
[RecipientType] [int] NULL,
[IsHoldable] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_UsrSMSTel_IsHoldable] DEFAULT ('N')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[UsrSMSTel] ADD CONSTRAINT [PK__UsrSMSTe__FFEE74517C6B4072] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
