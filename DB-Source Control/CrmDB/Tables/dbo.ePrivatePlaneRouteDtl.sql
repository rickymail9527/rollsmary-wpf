CREATE TABLE [dbo].[ePrivatePlaneRouteDtl]
(
[RowID] [bigint] NOT NULL,
[wBookingPrivatePlaneRid] [bigint] NOT NULL,
[wLine] [int] NOT NULL,
[wCityCd] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsReturn] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDepartureAirportRid] [bigint] NOT NULL,
[wArrivalAirportRid] [bigint] NOT NULL,
[wTakeOffDt] [datetime2] NOT NULL,
[wArrivalDt] [datetime2] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wIsDestination] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__ePrivateP__wIsDe__505E47B2] DEFAULT ('N')
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[ePrivatePlaneRouteDtl] ADD CONSTRAINT [PK_ePrivatePlaneRouteDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
