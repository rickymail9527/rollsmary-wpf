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
[wIsHelicopter] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mTravelAg__wIsHe__5AE46118] DEFAULT ('N'),
[wIsPrivatePlane] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mTravelAg__wIsPr__5BD88551] DEFAULT ('N'),
[wIsRestaurant] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mTravelAg__wIsRe__5CCCA98A] DEFAULT ('N'),
[wIsCheckIn] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mTravelAg__wIsCh__5DC0CDC3] DEFAULT ('N'),
[wIsVisa] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mTravelAg__wIsVi__5EB4F1FC] DEFAULT ('N'),
[wIsShip] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mTravelAg__wIsSh__5FA91635] DEFAULT ('N'),
[wIsTravelPac] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mTravelAg__wIsTr__609D3A6E] DEFAULT ('N'),
[wIsOtherExp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mTravelAg__wIsOt__102DE8AD] DEFAULT ('N')
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mTravelAgency] ADD CONSTRAINT [PK_mTravelAgency] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
