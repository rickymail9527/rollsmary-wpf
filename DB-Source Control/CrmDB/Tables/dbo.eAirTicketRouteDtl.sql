CREATE TABLE [dbo].[eAirTicketRouteDtl]
(
[RowID] [bigint] NOT NULL,
[wType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAirTicketRouteDtl_wType] DEFAULT ((-1)),
[wTypeRid] [bigint] NOT NULL,
[wPNRNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLine] [int] NOT NULL,
[wFlightType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAirline] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wClassCd] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsReturn] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDepartFlightNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDepartureAirportRid] [bigint] NOT NULL,
[wArrivalAirportRid] [bigint] NOT NULL,
[wDepartureTerminal] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wArrivalTerminal] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTakeOffDt] [datetime2] NOT NULL,
[wArrivalDt] [datetime2] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wIsWaiting] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eAirTicke__wIsWa__0C7D535A] DEFAULT ('N'),
[wExpiryDt] [datetime2] NULL,
[wIsDestination] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eAirTicke__wIsDe__4F6A2379] DEFAULT ('N')
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eAirTicketRouteDtl] ADD CONSTRAINT [PK_eAirTicketRouteDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_eAirTicketRouteDtl_01] ON [dbo].[eAirTicketRouteDtl] ([wType], [wAirline], [wStatus]) INCLUDE ([wArrivalAirportRid], [wArrivalDt], [wDepartureAirportRid], [wTakeOffDt], [wTypeRid]) ON [CRM_IDX]
GO
CREATE NONCLUSTERED INDEX [PI_eAirTicketRouteDtl_02] ON [dbo].[eAirTicketRouteDtl] ([wType], [wLine], [wStatus]) INCLUDE ([wTakeOffDt], [wTypeRid]) ON [CRM_IDX]
GO
