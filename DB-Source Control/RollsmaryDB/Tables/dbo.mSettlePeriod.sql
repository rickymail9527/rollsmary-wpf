CREATE TABLE [dbo].[mSettlePeriod]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__mSettlePe__wComp__1FEF4F2A] DEFAULT ((0)),
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mSettlePe__wYear__3335971A] DEFAULT (''),
[wMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mSettlePe__wMont__3429BB53] DEFAULT (''),
[wPeriod] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mSettlePe__wPeri__22CBBBD5] DEFAULT (''),
[wStartDate] [date] NOT NULL,
[wEndDate] [date] NOT NULL,
[wStartDateTime] [datetime2] NULL,
[wEndDateTime] [datetime2] NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mSettlePe__wUpdD__23BFE00E] DEFAULT ([dbo].[fnUTC8Now]()),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mSettlePeriod_wCageCodeIn] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mSettlePeriod] ADD CONSTRAINT [PK__mSettlePeriod__30592A6F] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PK_Period] ON [dbo].[mSettlePeriod] ([wCompNo], [wPeriodCodeIn], [wYear], [wMonth]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_mSettlePeriod01] ON [dbo].[mSettlePeriod] ([wCompNo], [wStartDate], [wEndDate]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_mSettlePeriod02] ON [dbo].[mSettlePeriod] ([wCompNo], [wStartDateTime], [wEndDateTime]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_mSettlePeriod_03] ON [dbo].[mSettlePeriod] ([wPeriodCodeIn]) INCLUDE ([wMonth], [wYear]) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [IX_mSettlePeriod_wStartDate_RowID_wCompNo_wPeriodCodeIn_wYear_wMonth_wPeriod_wEndDate_wUpdBy_wUpdDt] ON [dbo].[mSettlePeriod] ([wStartDate]) INCLUDE ([RowID], [wCompNo], [wEndDate], [wMonth], [wPeriod], [wPeriodCodeIn], [wUpdBy], [wUpdDt], [wYear]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_mSettlePeriod03] ON [dbo].[mSettlePeriod] ([wStartDateTime], [wEndDateTime]) INCLUDE ([wMonth]) ON [OLTP_DFG]
GO
