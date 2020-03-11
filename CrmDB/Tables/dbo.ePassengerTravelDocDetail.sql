CREATE TABLE [dbo].[ePassengerTravelDocDetail]
(
[RowID] [bigint] NOT NULL,
[wPassengerDetailsRid] [bigint] NOT NULL,
[wPersonTravelDocRid] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [nchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_ePassengerTravelDocDetail_01] ON [dbo].[ePassengerTravelDocDetail] ([wPassengerDetailsRid]) ON [CRM_DATA]
GO
