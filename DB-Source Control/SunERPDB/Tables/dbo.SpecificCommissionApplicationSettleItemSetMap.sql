CREATE TABLE [dbo].[SpecificCommissionApplicationSettleItemSetMap]
(
[AppRID] [bigint] NOT NULL,
[SettleItemSetRID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NULL,
[CreatedBy] [bigint] NULL,
[UpdDt] [datetime2] NULL,
[UpdBy] [bigint] NULL
)
GO
ALTER TABLE [dbo].[SpecificCommissionApplicationSettleItemSetMap] ADD CONSTRAINT [PK__Specific__F8E4E444EBEAFD09] PRIMARY KEY CLUSTERED  ([AppRID], [SettleItemSetRID])
GO
