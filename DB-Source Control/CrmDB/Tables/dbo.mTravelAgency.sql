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
[wIsHelicopter] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mTravelAg__wIsHe__77568294] DEFAULT ('N'),
[wIsPrivatePlane] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mTravelAg__wIsPr__784AA6CD] DEFAULT ('N'),
[wIsRestaurant] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mTravelAg__wIsRe__793ECB06] DEFAULT ('N'),
[wIsCheckIn] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mTravelAg__wIsCh__7A32EF3F] DEFAULT ('N'),
[wIsVisa] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mTravelAg__wIsVi__7B271378] DEFAULT ('N'),
[wIsShip] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mTravelAg__wIsSh__7C1B37B1] DEFAULT ('N'),
[wIsTravelPac] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mTravelAg__wIsTr__7D0F5BEA] DEFAULT ('N'),
[wIsOtherExp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mTravelAg__wIsOt__02F3E920] DEFAULT ('N')
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mTravelAgency] ADD CONSTRAINT [PK_mTravelAgency] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
