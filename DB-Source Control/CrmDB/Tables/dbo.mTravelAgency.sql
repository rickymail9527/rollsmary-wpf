CREATE TABLE [dbo].[mTravelAgency]
(
[RowID] [bigint] NOT NULL,
[wCode] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsHotel] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsAirTic] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsShowTic] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [int] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wIsTourGuide] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mTravelAgency_wIsTourGuide] DEFAULT ('N'),
[wIsLeading] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mTravelAgency_wIsLeading] DEFAULT ('N'),
[wIsPickup] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mTravelAgency_wIsPickup] DEFAULT ('N'),
[wIsHelicopter] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('N'),
[wIsPrivatePlane] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('N'),
[wIsRestaurant] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('N'),
[wIsCheckIn] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('N'),
[wIsVisa] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('N'),
[wIsShip] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('N'),
[wIsTravelPac] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('N'),
[wIsOtherExp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL DEFAULT ('N')
)
GO
ALTER TABLE [dbo].[mTravelAgency] ADD CONSTRAINT [PK_mTravelAgency] PRIMARY KEY CLUSTERED  ([RowID])
GO
