CREATE TABLE [dbo].[eOpenTranRequest]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF_eOpenTranRequest_wCompNo] DEFAULT ((0)),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wTranType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOpenTranRequest_wTranType] DEFAULT (''),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOpenTranRequest_wAgentCodeIn] DEFAULT (''),
[wCustomerRid] [bigint] NOT NULL CONSTRAINT [DF_eOpenTranRequest_wCustomerRid] DEFAULT ((0)),
[wMDUsrRid] [bigint] NOT NULL CONSTRAINT [DF_eOpenTranRequest_wMDUsrRid] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOpenTranRequest_wStatus] DEFAULT ('P'),
[wRemark] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOpenTranRequest_wRemark] DEFAULT (''),
[wSysRemark] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOpenTranRequest_wCurrCode] DEFAULT (''),
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eOpenTranRequest_wAmount] DEFAULT ((0)),
[wAction] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOpenTranRequest_wAction] DEFAULT (''),
[wOperator] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOpenTranRequest_wOperator] DEFAULT (''),
[wShowType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOpenTranRequest_wShowType] DEFAULT (''),
[wIsRead] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOpenTranRequest_wIsRead] DEFAULT ('N'),
[wIsIVR] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOpenTranRequest_wIsIVR] DEFAULT ('N'),
[wIVRAuthBy] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOpenTranRequest_wIVRAuthBy] DEFAULT (''),
[wIVRAuthDt] [datetime2] NOT NULL,
[wCageAuthBy] [bigint] NULL,
[wGUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eOpenTranRequest_wGUID] DEFAULT (''),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wCageUpdBy] [bigint] NULL,
[wCageUpdDt] [datetime2] NULL
)
GO
ALTER TABLE [dbo].[eOpenTranRequest] ADD CONSTRAINT [PK_eOpenTranRequest] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [eOpenTranRequest_01_wAgentCodeIn] ON [dbo].[eOpenTranRequest] ([wAgentCodeIn])
GO
CREATE NONCLUSTERED INDEX [eOpenTranRequest_02_Date] ON [dbo].[eOpenTranRequest] ([wCurDateTime])
GO
CREATE NONCLUSTERED INDEX [eOpenTranRequest_03_TranType] ON [dbo].[eOpenTranRequest] ([wTranType], [wAction], [wOperator], [wCurDateTime])
GO
