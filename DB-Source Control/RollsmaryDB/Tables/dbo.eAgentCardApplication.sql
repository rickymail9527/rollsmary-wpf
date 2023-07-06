CREATE TABLE [dbo].[eAgentCardApplication]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF_eAgentCardApplication_wCompNo] DEFAULT ((0)),
[wFormNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wFormNo] DEFAULT (''),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wAgentCodeIn] DEFAULT (''),
[wAgentCode] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wAgentCode] DEFAULT (''),
[wAgentCode_Old] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wAgentCode_Old] DEFAULT (''),
[wMainCardCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wMainCardCodeIn] DEFAULT (''),
[wCardCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wCardCodeIn] DEFAULT (''),
[wCardNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wCardNo] DEFAULT (''),
[wCName_First] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wCName_First] DEFAULT (''),
[wCName_Last] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wCName_Last] DEFAULT (''),
[wEName_First] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wEName_First] DEFAULT (''),
[wEName_Last] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wEName_Last] DEFAULT (''),
[wNameOnCard] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wNameOnCard] DEFAULT (''),
[wGender] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wGender] DEFAULT ('M'),
[wBirthDay] [date] NOT NULL,
[wTelCountryCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wTelCountryCode] DEFAULT (''),
[wTelNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL CONSTRAINT [DF_eAgentCardApplication_wTelNo] DEFAULT (''),
[wCreditAmt] [numeric] (22, 2) NOT NULL CONSTRAINT [DF_eAgentCardApplication_wCreditAmt] DEFAULT ((0)),
[wCardCollection] [int] NOT NULL CONSTRAINT [DF_eAgentCardApplication_wCardCollection] DEFAULT ((0)),
[wIdNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wApplicationType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentCardApplication_wApplicationType] DEFAULT ('A'),
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF_eAgentCardApplication_wCurDateTime] DEFAULT ([dbo].[fnUTC8Now]()),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eAgentCar__wUpdD__70D79AEA] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[eAgentCardApplication] ADD CONSTRAINT [PK_eAgentCardApplication] PRIMARY KEY CLUSTERED ([RowID])
GO
