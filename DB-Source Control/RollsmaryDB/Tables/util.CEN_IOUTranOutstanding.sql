CREATE TABLE [util].[CEN_IOUTranOutstanding]
(
[wRowNum] [int] NOT NULL IDENTITY(1, 1),
[RowID] [bigint] NULL,
[wCompNo] [int] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NULL,
[wOverdueDate] [date] NULL,
[wRefNo] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__CEN_IOUTr__wAmou__0B9B4228] DEFAULT ((0)),
[wOutstanding] [numeric] (18, 4) NULL,
[wTranType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCategory] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustomerRID] [bigint] NULL,
[wIsNeverSettle] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__CEN_IOUTr__wIsNe__0C8F6661] DEFAULT ('N'),
[wIsSingleFullSettle] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__CEN_IOUTr__wIsSi__0D838A9A] DEFAULT ('N')
) ON [OLTP_DFG]
GO
ALTER TABLE [util].[CEN_IOUTranOutstanding] ADD CONSTRAINT [PK__CEN_IOUT__6493CE69AF3346AE] PRIMARY KEY CLUSTERED  ([wRowNum]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_sIOUTran02] ON [util].[CEN_IOUTranOutstanding] ([wOutstanding]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_sIOUTran01] ON [util].[CEN_IOUTranOutstanding] ([wRefNo]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
