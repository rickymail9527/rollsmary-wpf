CREATE TABLE [dbo].[RemittanceTranExchange]
(
[RowID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL,
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[BatchUUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[UUID] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[UpdBy] [bigint] NULL,
[UpdDT] [datetime2] NULL,
[AuthBy] [bigint] NULL,
[ResponseStatus] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_RemittanceTranExchange_RecStatus] DEFAULT ('O'),
[RemittanceRecStatus] [int] NOT NULL,
[CancelRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_RemittanceTranExchange_CancelRemark] DEFAULT (''),
[ReservedBy] [bigint] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[RemittanceTranExchange] ADD CONSTRAINT [PK_RemittanceTranExchange] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
