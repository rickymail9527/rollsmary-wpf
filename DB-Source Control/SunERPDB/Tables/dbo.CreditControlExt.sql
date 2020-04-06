CREATE TABLE [dbo].[CreditControlExt]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_CreditControlExt_RowID] DEFAULT ((0)),
[CompNo] [int] NOT NULL CONSTRAINT [DF_CreditControlExt_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlExt_CageCodeIn] DEFAULT (''),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_CreditControlExt_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlExt_AgentCodeIn] DEFAULT (''),
[InputDate] [date] NOT NULL CONSTRAINT [DF_CreditControlExt_InputDate] DEFAULT (''),
[Content] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlExt_Content] DEFAULT (''),
[ContentType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlExt_ContentType] DEFAULT (''),
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlExt_CurrCode] DEFAULT (''),
[Amount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_CreditControlExt_Amount] DEFAULT ((0)),
[RecType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlExt_RecType] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CreditControlExt_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CreditControlExt_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[CreditControlExt] ADD CONSTRAINT [PK_CreditControlExt] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'For AppointmentType
 CREDIT - 批額
ADD      - 加額', 'SCHEMA', N'dbo', 'TABLE', N'CreditControlExt', 'COLUMN', N'ContentType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'SPECCOMM  - 特批佣金差, APPOINTMENT   - 約見 .PENALTY   - 利息問題 ', 'SCHEMA', N'dbo', 'TABLE', N'CreditControlExt', 'COLUMN', N'RecType'
GO
