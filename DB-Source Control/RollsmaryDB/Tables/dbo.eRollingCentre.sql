CREATE TABLE [dbo].[eRollingCentre]
(
[RowID] [bigint] NOT NULL,
[wBatchGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSystage] [int] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRateType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsSkipNation] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSettleCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRefNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF_eRollingCentre_wCompNo] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_eRollingCentre_wUpdBy] DEFAULT ((0)),
[wPlayType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRollingCentre_wPlayType] DEFAULT (''),
[wFxRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF_eRollingCentre_wFxRate] DEFAULT ((1)),
[wRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eRollingCentre_wRemark] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eRollingCentre] ADD CONSTRAINT [PK_eRollingCentre] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE UNIQUE NONCLUSTERED INDEX [PI_eRollingCentre02] ON [dbo].[eRollingCentre] ([wBatchGuid]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRollingCentre01] ON [dbo].[eRollingCentre] ([wBatchGuid], [wStatus], [wAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRollingCentre03] ON [dbo].[eRollingCentre] ([wPlayType]) INCLUDE ([wAgentCodeIn], [wBatchGuid], [wCompNo], [wCurrCode], [wRefNo], [wSettleCurrCode], [wUpdBy], [wUpdDt]) ON [OLTP_IFG]
GO
