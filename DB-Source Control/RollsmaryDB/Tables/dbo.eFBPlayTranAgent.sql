CREATE TABLE [dbo].[eFBPlayTranAgent]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wFBPlayTranRID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wParticipantName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wParticipantType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRatio] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eFBPlayTr__wRati__704B2900] DEFAULT ((0)),
[wCommRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eFBPlayTr__wComm__713F4D39] DEFAULT ((0)),
[wUpdBy] [bigint] NULL CONSTRAINT [DF__eFBPlayTr__wUpdB__72337172] DEFAULT ((0)),
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eFBPlayTr__wUpdD__732795AB] DEFAULT ([dbo].[fnUTC8Now]()),
[wShareRatio] [numeric] (18, 4) NULL CONSTRAINT [DF__eFBPlayTr__wShar__741BB9E4] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eFBPlayTranAgent] ADD CONSTRAINT [PK_eFBPlayTranAgent] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
