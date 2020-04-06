CREATE TABLE [dbo].[eFBPlayTranAgent]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wFBPlayTranRID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wParticipantName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wParticipantType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRatio] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eFBPlayTr__wRati__7834CCDD] DEFAULT ((0)),
[wCommRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eFBPlayTr__wComm__7928F116] DEFAULT ((0)),
[wUpdBy] [bigint] NULL CONSTRAINT [DF__eFBPlayTr__wUpdB__7A1D154F] DEFAULT ((0)),
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eFBPlayTr__wUpdD__509BDCCF] DEFAULT ([dbo].[fnUTC8Now]()),
[wShareRatio] [numeric] (18, 4) NULL CONSTRAINT [DF_eFBPlayTranAgent_wShareRatio] DEFAULT ((0))
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eFBPlayTranAgent] ADD CONSTRAINT [PK_eFBPlayTranAgent] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
