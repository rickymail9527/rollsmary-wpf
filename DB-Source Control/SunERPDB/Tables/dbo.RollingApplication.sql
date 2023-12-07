CREATE TABLE [dbo].[RollingApplication]
(
[RowID] [bigint] NOT NULL,
[CompNo] [int] NULL CONSTRAINT [DF_RollingApplication_CompNo] DEFAULT ((0)),
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_RollingApplication_CurrCode] DEFAULT (''),
[AppliedAmt] [numeric] (18, 4) NULL CONSTRAINT [DF_RollingApplication_AppliedAmt] DEFAULT ((0)),
[StartDateTime] [datetime2] NULL,
[EndDateTime] [datetime2] NULL,
[TokenStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_RollingApplication_TokenStatus] DEFAULT ('N'),
[TokenUpdBy] [bigint] NULL,
[TokenUpdDt] [datetime2] NULL,
[ProgramCentreRID] [bigint] NULL
)
GO
ALTER TABLE [dbo].[RollingApplication] ADD CONSTRAINT [PK_RollingApplication] PRIMARY KEY CLUSTERED ([RowID])
GO
