CREATE TABLE [dbo].[eOperateTranComp]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wOperateTranRID] [bigint] NOT NULL,
[wOperateCompRID] [bigint] NOT NULL,
[wRatio] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eOperateT__wRati__5575A085] DEFAULT ((0)),
[wUpdBy] [bigint] NULL CONSTRAINT [DF__eOperateT__wUpdB__5669C4BE] DEFAULT ((0)),
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eOperateT__wUpdD__71FCD09A] DEFAULT ([dbo].[fnUTC8Now]()),
[wCommRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eOperateT__wComm__76F9BD3D] DEFAULT ((0)),
[wFromApp] [bit] NOT NULL CONSTRAINT [DF__eOperateT__wFrom__6471C405] DEFAULT ((0)),
[wAgentCodeInBid] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLock] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOperateTranComp_wLock] DEFAULT ('N')
) ON [PRIMARY]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eOperateTranComp] ADD CONSTRAINT [eOperateTranComp_pk] PRIMARY KEY CLUSTERED  ([RowID]) WITH (DATA_COMPRESSION = PAGE) ON [PRIMARY]
GO
