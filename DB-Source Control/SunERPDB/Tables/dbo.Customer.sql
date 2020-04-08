CREATE TABLE [dbo].[Customer]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_Customer_RowID] DEFAULT ((0)),
[CustomerID] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Customer_CustomerID] DEFAULT (''),
[CustName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Customer_CustName] DEFAULT (''),
[NickName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Customer_NickName] DEFAULT (''),
[BirthDate] [date] NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_Customer_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[Nationality] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Customer_Nationality] DEFAULT (''),
[PlaceOfBirth] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Customer_PlaceOfBirth] DEFAULT (''),
[Sex] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Customer_Sex] DEFAULT (''),
[Lang] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Customer_Lang] DEFAULT (''),
[SMSLang] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Customer_SMSLang] DEFAULT (''),
[IsOwner] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Customer_IsOwner] DEFAULT (''),
[Introducer] [bigint] NOT NULL CONSTRAINT [DF_Customer_Introducer] DEFAULT ((0)),
[CustRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Customer_CustRemark] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Customer_Status] DEFAULT (''),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_Customer_UpdBy] DEFAULT ((0)),
[UpdDt] [datetime2] NOT NULL CONSTRAINT [DF_Customer_UpdDt] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[Customer] ADD CONSTRAINT [PK_Customer] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [Customer_idx01] ON [dbo].[Customer] ([CustomerID], [CrtTimestamp], [RecStatus]) INCLUDE ([RowID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
