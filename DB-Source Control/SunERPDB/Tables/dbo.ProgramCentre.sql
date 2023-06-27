CREATE TABLE [dbo].[ProgramCentre]
(
[RowID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_ProgramCentre_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ProgramGroupRID] [bigint] NOT NULL,
[ProgramRID] [bigint] NOT NULL,
[RefNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CustType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CustomerRID] [bigint] NOT NULL,
[CustName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[NickName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[IDType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[IDNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL CONSTRAINT [DF_ProgramCentre_IDNo] DEFAULT (''),
[CustRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[BirthDate] [date] NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ProgramCentre_RecStatus] DEFAULT ('P'),
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CapitalAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_ProgramCentre_CapitalAmt] DEFAULT ((0)),
[StartDate] [date] NOT NULL,
[EndDate] [date] NOT NULL,
[ExpFreeAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_ProgramCentre_ExpFreeAmt] DEFAULT ((0)),
[Remark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ProgramCentre_Remark] DEFAULT (''),
[ReferrerRID] [bigint] NOT NULL CONSTRAINT [DF_ProgramCentre_ReferrerRID] DEFAULT ((0)),
[ReferrerRecStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ProgramCentre_ReferrerRecStatus] DEFAULT (''),
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_ProgramCentre_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[ProgramCentre] ADD CONSTRAINT [PK_ProgramCentre] PRIMARY KEY CLUSTERED ([RowID])
GO
