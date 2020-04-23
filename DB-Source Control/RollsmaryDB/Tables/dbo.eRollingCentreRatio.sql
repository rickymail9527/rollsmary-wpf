CREATE TABLE [dbo].[eRollingCentreRatio]
(
[RowID] [bigint] NOT NULL,
[wBatchGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRollTypeCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRollKey] [numeric] (18, 4) NOT NULL,
[wRatio] [numeric] (18, 4) NOT NULL,
[wRollKeyReal] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eRollingCentreRatio_wRollKeyReal] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eRollingCentreRatio] ADD CONSTRAINT [eRollingCentreRatio_pk] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRollingCentreRatio01] ON [dbo].[eRollingCentreRatio] ([wBatchGuid]) INCLUDE ([wRatio], [wRollKey], [wRollTypeCode]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
