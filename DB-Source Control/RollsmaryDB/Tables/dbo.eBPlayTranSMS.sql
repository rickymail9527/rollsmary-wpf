CREATE TABLE [dbo].[eBPlayTranSMS]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wDate] [date] NULL,
[wSMSType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRecType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wBPlayTranRID] [bigint] NULL,
[wBPlayTranDtlRID] [bigint] NULL,
[wSMSRID] [bigint] NULL,
[wMessage] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSendDateTime] [datetime2] NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eBPlayTra__wUpdD__78015961] DEFAULT ([dbo].[fnUTC8Now]()),
[wNeedNotSend] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBPlayTra__wNeed__78F57D9A] DEFAULT ('N')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eBPlayTranSMS] ADD CONSTRAINT [PK__eBPlay__FFEE745103588B68] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
