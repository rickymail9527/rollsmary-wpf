CREATE TABLE [dbo].[TripCentre]
(
[RowID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_TripCentre_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RefNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecTitle] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[IsDefaultTitle] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CustName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[StartDate] [date] NOT NULL,
[EndDate] [date] NOT NULL,
[RecStatus] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_TripCentre_RecStatus] DEFAULT ('PENDING'),
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[MaxCapitalAmt] [numeric] (18, 4) NOT NULL,
[TtlCapitalAmt] [numeric] (18, 4) NOT NULL,
[RollingAmt] [numeric] (18, 4) NOT NULL,
[RollingMultiple] [numeric] (12, 6) NOT NULL,
[WinLoss] [numeric] (18, 4) NOT NULL,
[CommAmt] [numeric] (18, 4) NOT NULL,
[BonusShareAmt] [numeric] (18, 4) NOT NULL,
[BonusShareSettleAmt] [numeric] (18, 4) NOT NULL,
[Remark] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_TripCentre_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_TripCentre_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[TripCentre] ADD CONSTRAINT [PK_TripCentre] PRIMARY KEY CLUSTERED ([RowID])
GO
