CREATE TABLE [dbo].[eForeignTranAgent]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wForeignTranRID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wParticipantName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wParticipantType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRatio] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eForeignT__wRati__64CE895C] DEFAULT ((0)),
[wCommRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eForeignT__wComm__65C2AD95] DEFAULT ((0)),
[wUpdBy] [bigint] NULL CONSTRAINT [DF__eForeignT__wUpdB__66B6D1CE] DEFAULT ((0)),
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eForeignT__wUpdD__67AAF607] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eForeignTranAgent] ADD CONSTRAINT [PK_eForeignTranAgent] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO
