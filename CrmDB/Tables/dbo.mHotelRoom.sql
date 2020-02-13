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
[wMaxPeopleQty] [int] NOT NULL CONSTRAINT [DF__mHotelRoo__wMaxP__525B9EBD] DEFAULT ((1)),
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
[wIsMinibarFree] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotelRoo__wIsMi__13F457F0] DEFAULT ('N'),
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
EXEC sp_addextendedproperty N'MS_Description', N'All Lock押金', 'SCHEMA', N'dbo', 'TABLE', N'mHotelRoom', 'COLUMN', N'wAllLockDeposit'
GO
EXEC sp_addextendedproperty N'MS_Description', N'All Open押金', 'SCHEMA', N'dbo', 'TABLE', N'mHotelRoom', 'COLUMN', N'wAllOpenDeposit'
GO
EXEC sp_addextendedproperty N'MS_Description', N'床類', 'SCHEMA', N'dbo', 'TABLE', N'mHotelRoom', 'COLUMN', N'wBedType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'早餐', 'SCHEMA', N'dbo', 'TABLE', N'mHotelRoom', 'COLUMN', N'wBreakfastType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'可否加床位', 'SCHEMA', N'dbo', 'TABLE', N'mHotelRoom', 'COLUMN', N'wCanExtBedType'
GO
EXEC sp_addextendedproperty N'MS_Description', N'房間使用條款(中)', 'SCHEMA', N'dbo', 'TABLE', N'mHotelRoom', 'COLUMN', N'wCRoomCondition'
GO
EXEC sp_addextendedproperty N'MS_Description', N'房間描述(中)', 'SCHEMA', N'dbo', 'TABLE', N'mHotelRoom', 'COLUMN', N'wCRoomDescription'
GO
EXEC sp_addextendedproperty N'MS_Description', N'房間簡述(中)', 'SCHEMA', N'dbo', 'TABLE', N'mHotelRoom', 'COLUMN', N'wCRoomIntroduction'
GO
EXEC sp_addextendedproperty N'MS_Description', N'房間使用條款(英)', 'SCHEMA', N'dbo', 'TABLE', N'mHotelRoom', 'COLUMN', N'wERoomCondition'
GO
EXEC sp_addextendedproperty N'MS_Description', N'房間描述(英)', 'SCHEMA', N'dbo', 'TABLE', N'mHotelRoom', 'COLUMN', N'wERoomDescription'
GO
EXEC sp_addextendedproperty N'MS_Description', N'房間簡述(英)', 'SCHEMA', N'dbo', 'TABLE', N'mHotelRoom', 'COLUMN', N'wERoomIntroduction'
GO
EXEC sp_addextendedproperty N'MS_Description', N'長房', 'SCHEMA', N'dbo', 'TABLE', N'mHotelRoom', 'COLUMN', N'wIsLongRoom'
GO
EXEC sp_addextendedproperty N'MS_Description', N'免費Mini Bar', 'SCHEMA', N'dbo', 'TABLE', N'mHotelRoom', 'COLUMN', N'wIsMinibarFree'
GO
EXEC sp_addextendedproperty N'MS_Description', N'上鎖Mini Bar', 'SCHEMA', N'dbo', 'TABLE', N'mHotelRoom', 'COLUMN', N'wIsMinibarLock'
GO
EXEC sp_addextendedproperty N'MS_Description', N'非吸菸房', 'SCHEMA', N'dbo', 'TABLE', N'mHotelRoom', 'COLUMN', N'wIsNoSmoking'
GO
EXEC sp_addextendedproperty N'MS_Description', N'吸菸房', 'SCHEMA', N'dbo', 'TABLE', N'mHotelRoom', 'COLUMN', N'wIsSmoking'
GO
EXEC sp_addextendedproperty N'MS_Description', N'SunTrip使用', 'SCHEMA', N'dbo', 'TABLE', N'mHotelRoom', 'COLUMN', N'wIsSunTrip'
GO
EXEC sp_addextendedproperty N'MS_Description', N'入住人數上限', 'SCHEMA', N'dbo', 'TABLE', N'mHotelRoom', 'COLUMN', N'wMaxPeopleQty'
GO
EXEC sp_addextendedproperty N'MS_Description', N'房間面積', 'SCHEMA', N'dbo', 'TABLE', N'mHotelRoom', 'COLUMN', N'wRoomArea'
GO
