CREATE TABLE [dbo].[CreditControlLitigateDtl]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_CreditControlLitigateDtl_RowID] DEFAULT ((0)),
[CreditLitigateRID] [bigint] NOT NULL CONSTRAINT [DF_CreditControlLitigateDtl_CreditLitigateRID] DEFAULT ((0)),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_CreditControlLitigateDtl_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[RecDate] [date] NOT NULL CONSTRAINT [DF_CreditControlLitigateDtl_RecDate] DEFAULT ([dbo].[fnUTC8Now]()),
[RecRemark] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlLitigateDtl_RecRemark] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlLitigateDtl_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CreditControlLitigateDtl_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CreditControlLitigateDtl_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[CreditControlLitigateDtl] ADD CONSTRAINT [PK_CreditControlLitigateDtl] PRIMARY KEY CLUSTERED  ([RowID])
GO
