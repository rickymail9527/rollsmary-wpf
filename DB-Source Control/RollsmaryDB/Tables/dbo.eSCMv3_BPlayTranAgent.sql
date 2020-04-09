CREATE TABLE [dbo].[eSCMv3_BPlayTranAgent]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wBPlayTranRID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wParticipantName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wParticipantType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRatio] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSCMv3_BP__wRati__295E4D34] DEFAULT ((0)),
[wCommRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eSCMv3_BP__wComm__2A52716D] DEFAULT ((0)),
[wUpdBy] [bigint] NULL CONSTRAINT [DF__eSCMv3_BP__wUpdB__2B4695A6] DEFAULT ((0)),
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eSCMv3_BP__wUpdD__2C3AB9DF] DEFAULT ([dbo].[fnUTC8Now]()),
[wShareRatio] [numeric] (18, 4) NULL CONSTRAINT [DF_eSCMv3_BPlayTranAgent_wShareRatio] DEFAULT ((0)),
[wRefBPlayNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSCMv3_BPlayTranAgent_wRefBPlayNo] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eSCMv3_BPlayTranAgent] ADD CONSTRAINT [PK_eSCMv3_BPlayTranAgent] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSCMv3_BPlayTranAgent01] ON [dbo].[eSCMv3_BPlayTranAgent] ([wBPlayTranRID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
