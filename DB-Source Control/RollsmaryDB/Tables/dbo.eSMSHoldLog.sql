CREATE TABLE [dbo].[eSMSHoldLog]
(
[RowID] [bigint] NOT NULL,
[wTableName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTableRowID] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wApiName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eSMSHoldLog__wApiName] DEFAULT (''),
[wQueryStr] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eSMSHoldLog__wQueryStr] DEFAULT (''),
[wPostData] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTranType] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSMSHoldLog__wTranType] DEFAULT ('I'),
[wSrc] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSMSHoldLog__wSrc] DEFAULT ('UOCard'),
[wResponse] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFailCnt] [int] NULL CONSTRAINT [DF__eSMSHoldLog__wFailCnt] DEFAULT ((0)),
[wReferRID] [bigint] NULL,
[wStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wActionDt] [datetime2] NULL,
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eSMSHoldLog__wType] DEFAULT (''),
[wQueueType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSMSHoldLog__wQueueType] DEFAULT (''),
[wPriority] [int] NOT NULL CONSTRAINT [DF__eSMSHoldLog__wPriority] DEFAULT ((5)),
[wUpdDt] [datetime2] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eSMSHoldLog] ADD CONSTRAINT [PK_eSMSHoldLog] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
