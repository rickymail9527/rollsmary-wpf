CREATE TABLE [dbo].[PitTranRequest_Api]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_PitTranRequest_Api_RowID] DEFAULT ((0)),
[CompNo] [int] NOT NULL CONSTRAINT [DF_PitTranRequest_Api_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranRequest_Api_CageCodeIn] DEFAULT (''),
[TicketNumber] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranRequest_Api_TicketNumber] DEFAULT (''),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_PitTranRequest_Api_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranRequest_Api_AgentCodeIn] DEFAULT (''),
[CustType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranRequest_Api_CustType] DEFAULT (''),
[CustReferRID] [bigint] NOT NULL CONSTRAINT [DF_PitTranRequest_Api_CustReferRID] DEFAULT ((0)),
[CustName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranRequest_Api_CustName] DEFAULT (''),
[CustTel] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranRequest_Api_CustTel] DEFAULT (''),
[TranType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranRequest_Api_TranType] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranRequest_Api_RecStatus] DEFAULT ('W'),
[ResponseRemark] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[IVRPwd] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranRequest_Api_IVRPwd] DEFAULT (''),
[SeqNo] [int] NOT NULL CONSTRAINT [DF_PitTranRequest_Api_SeqNo] DEFAULT ((0)),
[AuthAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranRequest_Api_AuthAgentCodeIn] DEFAULT (''),
[ImportRID] [bigint] NOT NULL CONSTRAINT [DF_PitTranRequest_Api_ImportRID] DEFAULT ((0)),
[AppointmentDT] [datetime2] NOT NULL CONSTRAINT [DF_PitTranRequest_Api_AppointmentDT] DEFAULT ([dbo].[fnUTC8Now]()),
[RequestID] [bigint] NOT NULL CONSTRAINT [DF_PitTranRequest_Api_RequestId] DEFAULT ((0)),
[TableTranRID] [bigint] NOT NULL CONSTRAINT [DF_PitTranRequest_Api_TableTranRID] DEFAULT ((0)),
[AppointmentCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranRequest_Api_AppointmentCode] DEFAULT (''),
[Title] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranRequest_Api_Title] DEFAULT (''),
[AppointmentContent] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranRequest_Api_AppointmentContent] DEFAULT (''),
[ShowType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranRequest_Api_ShowType] DEFAULT (''),
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranRequest_Api_CurrCode] DEFAULT (''),
[Amt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_PitTranRequest_Api_Amt] DEFAULT ((0)),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_PitTranRequest_Api_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_PitTranRequest_Api_UpdDT] DEFAULT ([dbo].[fnUTC8Now]()),
[IVRType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranRequest_Api_IVRType] DEFAULT (''),
[CancelReason] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranRequest_Api_CancelReason] DEFAULT (''),
[LoginAppAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitTranRequest_Api_loginAppAgentCodeIn] DEFAULT ('')
)
GO
ALTER TABLE [dbo].[PitTranRequest_Api] ADD CONSTRAINT [PK_PitTranRequest_Api] PRIMARY KEY CLUSTERED  ([RowID])
GO
