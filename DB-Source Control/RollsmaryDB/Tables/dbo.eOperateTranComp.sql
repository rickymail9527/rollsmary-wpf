CREATE TABLE [dbo].[eOperateTranComp]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wOperateTranRID] [bigint] NOT NULL,
[wOperateCompRID] [bigint] NOT NULL,
[wRatio] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eOperateT__wRati__727D8A35] DEFAULT ((0)),
[wUpdBy] [bigint] NULL CONSTRAINT [DF__eOperateT__wUpdB__7371AE6E] DEFAULT ((0)),
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eOperateT__wUpdD__7465D2A7] DEFAULT ([dbo].[fnUTC8Now]()),
[wCommRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eOperateT__wComm__7559F6E0] DEFAULT ((0)),
[wFromApp] [bit] NOT NULL CONSTRAINT [DF__eOperateT__wFrom__764E1B19] DEFAULT ((0)),
[wAgentCodeInBid] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLock] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eOperateT__wLock__77423F52] DEFAULT ('N')
) ON [OLTP_DFG]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eOperateTranComp] ADD CONSTRAINT [eOperateTranComp_pk] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO
