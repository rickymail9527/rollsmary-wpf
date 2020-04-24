CREATE TABLE [dbo].[eAgentJunket]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__eAgentJun__wComp__2E092FAE] DEFAULT ((0)),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wJunketID] [bigint] NOT NULL,
[wJoinDate] [date] NULL,
[wCredit] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eAgentJun__wCred__2EFD53E7] DEFAULT ((0)),
[wCapital] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eAgentJun__wCapi__2FF17820] DEFAULT ((0)),
[wMthInterest] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eAgentJun__wMthI__30E59C59] DEFAULT ((0)),
[wTerminateDate] [date] NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eAgentJun__wStat__31D9C092] DEFAULT ('A'),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eAgentJun__wUpdD__32CDE4CB] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eAgentJunket] ADD CONSTRAINT [PK__eAgentJu__FFEE74511B38F9B3] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
