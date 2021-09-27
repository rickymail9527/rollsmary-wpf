CREATE TABLE [dbo].[eIOURejectLog]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF_eIOURejectLog_wCurDateTime] DEFAULT ([dbo].[fnUTC8Now]()),
[wCompNo] [int] NOT NULL CONSTRAINT [DF_eIOURejectLog_wCompNo] DEFAULT ((0)),
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eIOURejectLog_wType] DEFAULT (''),
[wReason] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eIOURejectLog_wReason] DEFAULT (''),
[wAppByType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eIOURejectLog_wAppByType] DEFAULT (''),
[wApprovedBy] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eIOURejectLog_wApprovedBy] DEFAULT (''),
[wRole] [nchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eIOURejectLog_wRole] DEFAULT (''),
[wAgentCodeIn] [nvarchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eIOURejectLog_wAgentCodeIn] DEFAULT (''),
[wAgentCodeIn_Auth] [nvarchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eIOURejectLog_wAgentCodeIn_Auth] DEFAULT (''),
[wCustomer] [bigint] NOT NULL CONSTRAINT [DF_eIOURejectLog_wCustomer] DEFAULT ((0)),
[wTelbCustomerID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eIOURejectLog_wTelbCustomerID] DEFAULT (''),
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eIOURejectLog_wAmount] DEFAULT ((0)),
[wRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eIOURejectLog_wRemark] DEFAULT (''),
[wShowCreditInfo] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eIOURejectLog_wShowCreditInfo] DEFAULT ('N'),
[wShowUpLvlCreditInfo] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eIOURejectLog_wShowUpLvlCreditInfo] DEFAULT ('N'),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF_eIOURejectLog_wUpdBy] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_eIOURejectLog_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()),
[wDate] [date] NOT NULL CONSTRAINT [DF_eIOURejectLog_wDate] DEFAULT ([dbo].[fnUTC8Now]()),
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eIOURejectLog_wShift] DEFAULT (''),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eIOURejectLog_wCurrCode] DEFAULT (''),
[wOriginalMsg] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eIOURejectLog_wOriginalMsg] DEFAULT (''),
[wModifiedMsg] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eIOURejectLog_wModifiedMsg] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eIOURejectLog] ADD CONSTRAINT [PK_eIOURejectLog] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
