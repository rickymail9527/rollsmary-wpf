CREATE TABLE [dbo].[eAgentJunket]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__eAgentJun__wComp__34EB3767] DEFAULT ((0)),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wJunketID] [bigint] NOT NULL,
[wJoinDate] [date] NULL,
[wCredit] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eAgentJun__wCred__35DF5BA0] DEFAULT ((0)),
[wCapital] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eAgentJun__wCapi__36D37FD9] DEFAULT ((0)),
[wMthInterest] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eAgentJun__wMthI__37C7A412] DEFAULT ((0)),
[wTerminateDate] [date] NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eAgentJun__wStat__38BBC84B] DEFAULT ('A'),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eAgentJun__wUpdD__39AFEC84] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eAgentJunket] ADD CONSTRAINT [PK__eAgentJu__FFEE7451044B6461] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
