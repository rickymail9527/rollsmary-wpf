CREATE TABLE [dbo].[mCustomer]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCustCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustEName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wNickName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFeatureRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLikeRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAddress] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mCustomer__wAddr__25A691D2] DEFAULT (''),
[wOccupation] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPost] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSex] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mCustomer__wSex__269AB60B] DEFAULT (''),
[wBirthDate] [date] NULL,
[wBirthNationality] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mCustomer__wBirt__278EDA44] DEFAULT (''),
[wIDType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mCustomer__wIDTy__2882FE7D] DEFAULT (''),
[wIDNationality] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mCustomer__wIDNa__297722B6] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mCustomer__wUpdD__2A6B46EF] DEFAULT ([dbo].[fnUTC8Now]()),
[wIDNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wEliteCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wGroup] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wImportRid] [bigint] NULL,
[wGameOpUserId] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCreateDateTime] [datetime2] NULL,
[wToUpdateRID] [bigint] NULL CONSTRAINT [DF__mCustomer__wToUp__2B5F6B28] DEFAULT (NULL),
[wRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mCustomer__wRema__2C538F61] DEFAULT (''),
[wUpLvlCustomerRid] [bigint] NOT NULL CONSTRAINT [DF__mCustomer__wUpLv__2D47B39A] DEFAULT ((0)),
[wIsBlackList] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wBlackListRemark] [nvarchar] (400) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mCustomer] ADD CONSTRAINT [PK_mCustomer] PRIMARY KEY CLUSTERED  ([RowID]) WITH (ALLOW_PAGE_LOCKS=OFF) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_mCustomer_01] ON [dbo].[mCustomer] ([wAgentCodeIn], [wCustCName], [wStatus]) ON [OLTP_DFG]
GO
