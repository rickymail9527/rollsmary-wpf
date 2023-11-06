CREATE TABLE [dbo].[AdmissionIDFundInSource]
(
[RowID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[AdmissionID] [bigint] NOT NULL,
[UUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[TranType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Amount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AdmissionIDFundInSource_Amount] DEFAULT ((0)),
[TotSetAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AdmissionIDFundInSource_TotSetAmt] DEFAULT ((0)),
[ActualAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AdmissionIDFundInSource_ActualAmount] DEFAULT ((0)),
[ActualTotSetAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AdmissionIDFundInSource_TotSetActualAmt] DEFAULT ((0)),
[SourceType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Remark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[CurrCode_Org] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[FxRate] [numeric] (12, 6) NULL,
[CompNo_Org] [int] NULL,
[CageCodeIn_Org] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[AgentCodeIn_Org] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Amount_Org] [numeric] (18, 4) NULL CONSTRAINT [DF_AdmissionIDFundInSource_Amount_Org] DEFAULT ((0)),
[ActualAmount_Org] [numeric] (18, 4) NULL CONSTRAINT [DF_AdmissionIDFundInSource_Amount_Org1] DEFAULT ((0))
)
GO
ALTER TABLE [dbo].[AdmissionIDFundInSource] ADD CONSTRAINT [PK_eMTBSourceDtl] PRIMARY KEY CLUSTERED ([RowID])
GO
