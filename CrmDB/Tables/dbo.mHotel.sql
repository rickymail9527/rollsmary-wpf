CREATE TABLE [dbo].[mHotel]
(
[RowID] [bigint] NOT NULL,
[wCode] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLangCd] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mHotel_wLangCd] DEFAULT (''),
[wRegion] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDistrictCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsBase] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mHotel_wHasAllotment] DEFAULT ('N'),
[wAddress] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_mHotel_wAddress] DEFAULT (''),
[wRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_Table1_wRemarks] DEFAULT (''),
[wSmsRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSeqNo] [int] NOT NULL CONSTRAINT [DF_mHotel_wSeqNo] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mHotel_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wEname] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotel__wEname__5D01B3B4] DEFAULT (''),
[wJname] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotel__wJname__5DF5D7ED] DEFAULT (''),
[wThname] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotel__wThname__5EE9FC26] DEFAULT (''),
[wKname] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotel__wKname__5FDE205F] DEFAULT (''),
[wGetKeyMethod] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotel__wGetKeyM__5478F159] DEFAULT ('1'),
[wIsSunTrip] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotel__wIsSunTr__6A683278] DEFAULT ('N'),
[wDebitServiceCounter] [bigint] NOT NULL CONSTRAINT [DF__mHotel__wDebitSe__5073564B] DEFAULT ((0)),
[wHasWIFI] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotel__wHasWIFI__04B21460] DEFAULT ('Y'),
[wNeedEntrancePaper] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotel__wNeedEnt__05A63899] DEFAULT ('N'),
[wEntrancePaperTips] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotel__wEntranc__069A5CD2] DEFAULT (''),
[wRoomServiceDesc] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotel__wRoomSer__078E810B] DEFAULT (''),
[wHotelDesktopDesc] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotel__wHotelDe__0882A544] DEFAULT (''),
[wNeedPassengerName] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotel__wNeedPas__0976C97D] DEFAULT ('N'),
[wNeedPassengerID] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotel__wNeedPas__0A6AEDB6] DEFAULT ('N'),
[wNeedPassengerBirthday] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotel__wNeedPas__0B5F11EF] DEFAULT ('N'),
[wNeedUploadID] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotel__wNeedUpl__0C533628] DEFAULT ('N'),
[wUploadIDType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mHotel__wUploadP__0D475A61] DEFAULT (''),
[wRoomQtyOfPerID] [int] NOT NULL CONSTRAINT [DF__mHotel__wRoomQty__1B2B6564] DEFAULT ((0))
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mHotel] ADD CONSTRAINT [PK_mHotel] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_mHotel_02] ON [dbo].[mHotel] ([wCode]) INCLUDE ([wName]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_mHotel_01] ON [dbo].[mHotel] ([wRegion], [wIsBase], [wStatus]) INCLUDE ([RowID], [wCode], [wCrtBy], [wCurrCode], [wDistrictCd], [wEname], [wJname], [wKname], [wName], [wSeqNo], [wThname], [wUpdBy], [wUpdDt]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'MS_Description', N'扣數服務櫃台', 'SCHEMA', N'dbo', 'TABLE', N'mHotel', 'COLUMN', N'wDebitServiceCounter'
GO
EXEC sp_addextendedproperty N'MS_Description', N'入境紙提示', 'SCHEMA', N'dbo', 'TABLE', N'mHotel', 'COLUMN', N'wEntrancePaperTips'
GO
EXEC sp_addextendedproperty N'MS_Description', N'取匙方式（1：服務部，2：酒店前台, 3: 服務部/酒店前台）', 'SCHEMA', N'dbo', 'TABLE', N'mHotel', 'COLUMN', N'wGetKeyMethod'
GO
EXEC sp_addextendedproperty N'MS_Description', N'有WIFI', 'SCHEMA', N'dbo', 'TABLE', N'mHotel', 'COLUMN', N'wHasWIFI'
GO
EXEC sp_addextendedproperty N'MS_Description', N'前台描述', 'SCHEMA', N'dbo', 'TABLE', N'mHotel', 'COLUMN', N'wHotelDesktopDesc'
GO
EXEC sp_addextendedproperty N'MS_Description', N'SunTrip使用', 'SCHEMA', N'dbo', 'TABLE', N'mHotel', 'COLUMN', N'wIsSunTrip'
GO
EXEC sp_addextendedproperty N'MS_Description', N'入境紙', 'SCHEMA', N'dbo', 'TABLE', N'mHotel', 'COLUMN', N'wNeedEntrancePaper'
GO
EXEC sp_addextendedproperty N'MS_Description', N'出生日期', 'SCHEMA', N'dbo', 'TABLE', N'mHotel', 'COLUMN', N'wNeedPassengerBirthday'
GO
EXEC sp_addextendedproperty N'MS_Description', N'證件資料', 'SCHEMA', N'dbo', 'TABLE', N'mHotel', 'COLUMN', N'wNeedPassengerID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'客戶姓名', 'SCHEMA', N'dbo', 'TABLE', N'mHotel', 'COLUMN', N'wNeedPassengerName'
GO
EXEC sp_addextendedproperty N'MS_Description', N'上傳證件', 'SCHEMA', N'dbo', 'TABLE', N'mHotel', 'COLUMN', N'wNeedUploadID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'每個證件可訂房間數', 'SCHEMA', N'dbo', 'TABLE', N'mHotel', 'COLUMN', N'wRoomQtyOfPerID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'服務部描述', 'SCHEMA', N'dbo', 'TABLE', N'mHotel', 'COLUMN', N'wRoomServiceDesc'
GO
EXEC sp_addextendedproperty N'MS_Description', N'上傳證件方式（1：即時， 2： 后補）', 'SCHEMA', N'dbo', 'TABLE', N'mHotel', 'COLUMN', N'wUploadIDType'
GO
