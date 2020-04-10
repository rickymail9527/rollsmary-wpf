CREATE TABLE [dbo].[AppRegister]
(
[RowID] [bigint] NOT NULL,
[AppType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AppRegister_AppType] DEFAULT (''),
[MacAddress] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AppRegister_MacAddress] DEFAULT (''),
[MachineName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CompNo] [int] NOT NULL CONSTRAINT [DF_AppRegister_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_AppRegister_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[AppRegister] ADD CONSTRAINT [PK_AppRegister] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
