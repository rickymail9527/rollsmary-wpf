CREATE TABLE [dbo].[eRollingCentreInOut]
(
[RowID] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wBatchGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTranNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wInOutType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRollingCentreInOut_wRemark] DEFAULT (''),
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_eRollingCentreInOut_wUpdBy] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRollingCentreInOut_wStatus] DEFAULT ('A'),
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRollingCentreInOut_wGuid] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eRollingCentreInOut] ADD CONSTRAINT [PK_eRollingCentreInOut] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRollingCentreInOut01] ON [dbo].[eRollingCentreInOut] ([wBatchGuid], [wInOutType]) INCLUDE ([wAmount], [wRemark], [wUpdBy], [wUpdDt]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
