CREATE TABLE [dbo].[ItemPrintLocation]
(
[OrderItemRID] [bigint] NOT NULL,
[CompNo] [int] NOT NULL,
[FoodPrintLocSettingRID] [bigint] NOT NULL CONSTRAINT [DF_ItemPrintLocation_FoodPrintLocSettingRID] DEFAULT ((0)),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_ItemPrintLocation_UpdBy] DEFAULT ((1000000000)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_ItemPrintLocation_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[ItemPrintLocation] ADD CONSTRAINT [PK_ItemPrintLocation] PRIMARY KEY CLUSTERED  ([OrderItemRID], [CompNo])
GO
