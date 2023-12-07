CREATE TABLE [dbo].[FinAppTermsDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[FinAppTermsRid] [bigint] NOT NULL,
[LangCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_FinAppTermsDtl_LangCode] DEFAULT (''),
[TermsValue] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_FinAppTermsDtl_UpdBy] DEFAULT ((1000000000)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_FinAppTermsDtl_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[FinAppTermsDtl] ADD CONSTRAINT [PK_FinAppTermsDtl] PRIMARY KEY CLUSTERED ([RowID])
GO
