CREATE TABLE [dbo].[CreditControlContactDtl]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF__CreditCon__RowID__17D9F76D] DEFAULT ((0)),
[ContactRID] [bigint] NOT NULL CONSTRAINT [DF_CreditControlContactDtl_ContactRID] DEFAULT ((0)),
[RecType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecDate] [date] NOT NULL CONSTRAINT [DF_CreditControlContactDtl_RecDate] DEFAULT (''),
[RecStartDate] [date] NOT NULL CONSTRAINT [DF__CreditCon__RecSt__7A499486] DEFAULT (''),
[RecRemark] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlContactDtl_RecRemark] DEFAULT (''),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CreditControlContactDtl_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CreditControlContactDtl_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[CreditControlContactDtl] ADD CONSTRAINT [PK__CreditCo__FFEE7451F9A7F562] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'訴訟/資產', 'SCHEMA', N'dbo', 'TABLE', N'CreditControlContactDtl', 'COLUMN', N'RecType'
GO
