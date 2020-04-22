CREATE TABLE [dbo].[SMSHoldLog]
(
[RowID] [bigint] NOT NULL,
[TableName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[TableRowID] [bigint] NOT NULL,
[CurDateTime] [datetime2] NOT NULL,
[ApiName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__SMSHoldLog__ApiName] DEFAULT (''),
[QueryStr] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__SMSHoldLog__QueryStr] DEFAULT (''),
[PostData] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[TranType] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__SMSHoldLog__TranType] DEFAULT ('I'),
[Src] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__SMSHoldLog__Src] DEFAULT ('UOCard'),
[Response] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[FailCnt] [int] NULL CONSTRAINT [DF__SMSHoldLog__FailCnt] DEFAULT ((0)),
[ReferRID] [bigint] NULL,
[Status] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ActionDT] [datetime2] NULL,
[Type] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__SMSHoldLog__Type] DEFAULT (''),
[QueueType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__SMSHoldLog__QueueType] DEFAULT (''),
[Priority] [int] NOT NULL CONSTRAINT [DF__SMSHoldLog__Priority] DEFAULT ((5)),
[UpdDT] [datetime2] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[SMSHoldLog] ADD CONSTRAINT [PK_SMSHoldLog] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
