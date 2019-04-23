CREATE TABLE [dbo].[eOperateTranSMS]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wDate] [date] NULL,
[wSMSType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRecType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOperateTranRID] [bigint] NULL,
[wOperateTranDtlRID] [bigint] NULL,
[wMessage] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSendDateTime] [datetime2] NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eOperateT__wUpdD__78A9CE29] DEFAULT ([dbo].[fnUTC8Now]()),
[wNeedNotSend] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSMSRID] [bigint] NULL
) ON [PRIMARY]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eOperateTranSMS] ADD CONSTRAINT [eOperateTranSMS_pk] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [PRIMARY]
GO
