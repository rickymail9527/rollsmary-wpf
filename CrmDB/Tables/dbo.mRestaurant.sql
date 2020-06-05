CREATE TABLE [dbo].[mRestaurant]
(
[RowID] [bigint] NOT NULL,
[wName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCuisine] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLevel] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPhone] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wHotelRid] [bigint] NULL,
[wAddress] [nvarchar] (300) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wWorkHours] [nvarchar] (400) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRegion] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wNoOfSeat] [int] NOT NULL,
[wIsSign] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsBtm] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMinCharge] [numeric] (18, 4) NOT NULL,
[wMenu] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [int] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wAwards] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mRestaurantSettings_wAwards_1] DEFAULT (''),
[wDressRequire] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mRestaurant] ADD CONSTRAINT [PK_mRestaurantSettings] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'MS_Description', N'服飾要求', 'SCHEMA', N'dbo', 'TABLE', N'mRestaurant', 'COLUMN', N'wDressRequire'
GO
