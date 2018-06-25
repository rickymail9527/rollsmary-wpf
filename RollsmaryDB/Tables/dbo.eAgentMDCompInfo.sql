CREATE TABLE [dbo].[eAgentMDCompInfo]
(
[RowID] [bigint] NOT NULL,
[wRefRID] [bigint] NOT NULL,
[wWorkInfo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPosition] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsListed] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wListedNo] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNationality] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompScale] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wEstablishment] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBusiness] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompAsset] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wHasAssetCert] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wNationality] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wProvinceCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCityCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCountyCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStreetCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wHouse] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBuilding] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFloor] [nvarchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wBlock] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPostCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eAgentMDCompInfo] ADD CONSTRAINT [PK_eAgentMDCompInfo] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
