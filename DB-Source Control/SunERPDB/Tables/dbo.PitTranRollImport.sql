CREATE TABLE [dbo].[PitTranRollImport]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_PitTranRollImport_RowID] DEFAULT ((0)),
[PitTranRID] [bigint] NOT NULL CONSTRAINT [DF_PitTranRollImport_PitTranRID] DEFAULT ((0)),
[PitDate] [date] NOT NULL CONSTRAINT [DF_PitTranRollImport_Date] DEFAULT ([dbo].[fnUTC8Now]()),
[PitYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranRollImport_Year] DEFAULT (''),
[PitMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranRollImport_Month] DEFAULT (''),
[CrtTimestamp] [datetime2] NOT NULL,
[Rolling] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_PitTranRollImport_Rolling] DEFAULT ((0)),
[WinLoss] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_PitTranRollImport_WinLoss] DEFAULT ((0)),
[UUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranRollImport_Guid] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranRollImport_Status] DEFAULT (''),
[IsShiftSum] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranRollImport_IsShiftSum] DEFAULT (''),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_PitTranRollImport_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_PitTranRollImport_UpdDT] DEFAULT ([dbo].[fnUTC8Now]()),
[TableAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_PitTranRollImport_TableAmt] DEFAULT ((0)),
[TmpTableAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_PitTranRollImport_TmpTableAmt] DEFAULT ((0))
) ON [OLTP_DFG]
GO
