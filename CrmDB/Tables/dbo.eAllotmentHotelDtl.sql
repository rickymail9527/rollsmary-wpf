CREATE TABLE [dbo].[eAllotmentHotelDtl]
(
[RowID] [bigint] NOT NULL,
[wAllotmentHotelRid] [bigint] NOT NULL,
[wAllotmentGroupRid] [bigint] NOT NULL,
[wSunQty] [int] NOT NULL CONSTRAINT [DF_eAllotmentHotelDtl_wSunQty_1] DEFAULT ((0)),
[wMonQty] [int] NOT NULL CONSTRAINT [DF_eAllotmentHotelDtl_wMonQty_1] DEFAULT ((0)),
[wTueQty] [int] NOT NULL CONSTRAINT [DF_eAllotmentHotelDtl_wTueQty_1] DEFAULT ((0)),
[wWedQty] [int] NOT NULL CONSTRAINT [DF_eAllotmentHotelDtl_wWedQty_1] DEFAULT ((0)),
[wThuQty] [int] NOT NULL CONSTRAINT [DF_eAllotmentHotelDtl_wThuQty_1] DEFAULT ((0)),
[wFriQty] [int] NOT NULL CONSTRAINT [DF_eAllotmentHotelDtl_wFriQty_1] DEFAULT ((0)),
[wSatQty] [int] NOT NULL CONSTRAINT [DF_eAllotmentHotelDtl_wSatQty_1] DEFAULT ((0)),
[wSeqNo] [int] NOT NULL CONSTRAINT [DF_eAllotmentHotelDtl_wSeqNo] DEFAULT ((1)),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eAllotmentHotelDtl] ADD CONSTRAINT [PK_eAllotmentHotelDtl_1] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eAllotmentHotelDtl] ADD CONSTRAINT [FK_eAllotmentHotelDtl_eAllotmentHotel] FOREIGN KEY ([wAllotmentHotelRid]) REFERENCES [dbo].[eAllotmentHotel] ([RowID])
GO
ALTER TABLE [dbo].[eAllotmentHotelDtl] ADD CONSTRAINT [FK_eAllotmentHotelDtl_mAllotmentGroup] FOREIGN KEY ([wAllotmentGroupRid]) REFERENCES [dbo].[mAllotmentGroup] ([RowID])
GO
