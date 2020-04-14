CREATE TABLE [dbo].[mCustExternal]
(
[wCustomerRid] [bigint] NOT NULL,
[wCompType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCustomerID] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mCustExternal] ADD CONSTRAINT [PK_mCustExternal] PRIMARY KEY CLUSTERED  ([wCustomerRid]) ON [OLTP_DFG]
GO
