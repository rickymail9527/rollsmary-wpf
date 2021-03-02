CREATE TABLE [dbo].[mCustomerMapping]
(
[RowID] [bigint] NOT NULL,
[wCustomerRID] [bigint] NOT NULL,
[wMappingCustRID] [bigint] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mCustomerMapping] ADD CONSTRAINT [PK_mCustomerMapping] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
