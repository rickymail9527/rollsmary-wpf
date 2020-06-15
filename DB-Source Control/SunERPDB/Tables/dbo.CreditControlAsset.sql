CREATE TABLE [dbo].[CreditControlAsset]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_CreditControlAsset_RowID] DEFAULT ((0)),
[CompNo] [int] NOT NULL CONSTRAINT [DF_CreditControlAsset_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlAsset_CageCodeIn] DEFAULT (''),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_CreditControlAsset_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlAsset_AgentCodeIn] DEFAULT (''),
[AssetType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlAsset_AssetType] DEFAULT (''),
[Content] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlAsset_Content] DEFAULT (''),
[ContentRemark] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlAsset_ContentRemark] DEFAULT (''),
[CurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlAsset_CurrCode] DEFAULT (''),
[EstimateAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_CreditControlAsset_EstimateAmt] DEFAULT ((0)),
[DocumentRID] [bigint] NOT NULL CONSTRAINT [DF_CreditControlAsset_DocumentRID] DEFAULT ((0)),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CreditControlAsset_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CreditControlAsset_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[CreditControlAsset] ADD CONSTRAINT [PK_CreditControlAsset] PRIMARY KEY CLUSTERED  ([RowID])
GO
CREATE NONCLUSTERED INDEX [CreditControlAsset_idx01] ON [dbo].[CreditControlAsset] ([AgentCodeIn]) INCLUDE ([CrtTimestamp], [RecStatus])
GO
