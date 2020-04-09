CREATE TABLE [dbo].[eForeignTranSMS]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wDate] [date] NULL,
[wSMSType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRecType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wForeignTranRID] [bigint] NULL,
[wForeignTranDtlRID] [bigint] NULL,
[wSMSRID] [bigint] NULL,
[wMessage] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSendDateTime] [datetime2] NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eForeignT__wUpdD__409C15DE] DEFAULT ([dbo].[fnUTC8Now]()),
[wNeedNotSend] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eForeignTranSMS] ADD CONSTRAINT [PK__eForeign__FFEE745103588B68] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO
