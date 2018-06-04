CREATE TABLE [dbo].[eAgentMDInfo]
(
[RowID] [bigint] NOT NULL,
[wRefRID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFeature] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAddress] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPostCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAccountBook] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAccountBookRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCharacter] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentExperience] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wCName] DEFAULT (''),
[wEName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wEName] DEFAULT (''),
[wNickName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wNickName] DEFAULT (''),
[wSex] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wSex] DEFAULT (''),
[wBirthDate] [date] NULL,
[wAgentType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wAgentType] DEFAULT (''),
[wAccountType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wAccountType] DEFAULT (''),
[wNationality] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wNationality] DEFAULT (''),
[wIDType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wIDType] DEFAULT (''),
[wIDNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wIDNo] DEFAULT (''),
[wPassptExpiry] [date] NULL,
[wLang1] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wLang1] DEFAULT (''),
[wEmail] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wEmail] DEFAULT (''),
[wSMS_Remark] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wSMS_Remark] DEFAULT (''),
[wQQ] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wQQ] DEFAULT (''),
[wWeChat] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wWeChat] DEFAULT (''),
[wWhatsapp] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wWhatsapp] DEFAULT (''),
[wLine] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wLine] DEFAULT (''),
[wProvinceCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wProvinceCode] DEFAULT (''),
[wCityCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wCityCode] DEFAULT (''),
[wCountyCode] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentMDInfo_wCountyCode] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eAgentMDInfo] ADD CONSTRAINT [PK_eAgentMDInfo] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
