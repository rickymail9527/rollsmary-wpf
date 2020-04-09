CREATE TABLE [dbo].[mHotelRoom]
(
[RowID] [bigint] NOT NULL,
[wHotelRid] [bigint] NOT NULL,
[wCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wName] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mHotelRoom_wName] DEFAULT (''),
[wLangCd] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mHotelRoom_wLangCd] DEFAULT (''),
[wRemarks] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mHotelRoom_wRemarks] DEFAULT (''),
[wSeqNo] [int] NOT NULL CONSTRAINT [DF_mHotelRoom_wSeqNo] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Table1_wStatuc] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wEname] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotelRoo__wEnam__2F05DEDA] DEFAULT (''),
[wJname] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotelRoo__wJnam__2FFA0313] DEFAULT (''),
[wThname] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotelRoo__wThna__30EE274C] DEFAULT (''),
[wKname] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotelRoo__wKnam__31E24B85] DEFAULT (''),
[wMaxPeopleQty] [int] NOT NULL CONSTRAINT [DF__mHotelRoo__wMinP__6C507AEA] DEFAULT ((1)),
[wIsMinibarFree] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotelRoo__wIsMi__13F457F0] DEFAULT ('N'),
[wCanExtBedType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotelRoo__wCanE__6F2CE795] DEFAULT ('N'),
[wBedType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotelRoo__wBrea__70210BCE] DEFAULT (''),
[wBreakfastType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotelRoo__wBedT__71153007] DEFAULT (''),
[wCRoomIntroduction] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotelRoo__  
w__72095440] DEFAULT (''),
[wERoomIntroduction] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotelRoo__wERoo__534FC2F6] DEFAULT (''),
[wCRoomDescription] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotelRoo__wCRoo__73F19CB2] DEFAULT (''),
[wERoomDescription] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotelRoo__wERoo__74E5C0EB] DEFAULT (''),
[wCRoomCondition] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotelRoo__wCRoo__75D9E524] DEFAULT (''),
[wERoomCondition] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotelRoo__wERoo__76CE095D] DEFAULT (''),
[wIsSunTrip] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotelRoo__wIsSu__47DE104A] DEFAULT ('N'),
[wRoomArea] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mHotelRoo__wRoom__0F2FA2D3] DEFAULT ((0)),
[wAllOpenDeposit] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mHotelRoo__wAllO__120C0F7E] DEFAULT ((0)),
[wAllLockDeposit] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mHotelRoo__wAllL__130033B7] DEFAULT ((0)),
[wIsMinibarLock] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotelRoo__wIsMi__14E87C29] DEFAULT ('Y'),
[wIsSmoking] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotelRoo__wIsSm__15DCA062] DEFAULT ('N'),
[wIsNoSmoking] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotelRoo__wIsNo__16D0C49B] DEFAULT ('N'),
[wIsLongRoom] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotelRoo__wIsLo__74119843] DEFAULT ('N')
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mHotelRoom] ADD CONSTRAINT [PK_mHotelRoom] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mHotelRoom] ADD CONSTRAINT [FK_mHotelRoom_mHotel] FOREIGN KEY ([wHotelRid]) REFERENCES [dbo].[mHotel] ([RowID])
GO
