CREATE TABLE [dbo].[eRollTranDtlIOURatio]
(
[RowID] [bigint] NOT NULL,
[wReferRID] [bigint] NOT NULL CONSTRAINT [DF_eRollTranDtlIOURatio_wReferRID] DEFAULT ((0)),
[wRollTypeCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIOURefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRollTranDtlIOURatio_wIOURefNo] DEFAULT (''),
[wRatio] [numeric] (12, 6) NOT NULL CONSTRAINT [DF_eRollTranDtlIOURatio_wRatio] DEFAULT ((0)),
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eRollTranDtlIOURatio_wAmount] DEFAULT ((0)),
[wArchive] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRollTranDtlIOURatio_wArchive] DEFAULT ('N')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eRollTranDtlIOURatio] ADD CONSTRAINT [PK_eRollTranDtlIOURatio] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRollTranDtlIOURatio01] ON [dbo].[eRollTranDtlIOURatio] ([wReferRID]) ON [OLTP_IFG]
GO
