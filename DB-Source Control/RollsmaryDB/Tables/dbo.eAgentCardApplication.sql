CREATE TABLE [dbo].[eAgentCardApplication]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL CONSTRAINT [DF__eAgentCar__wComp__080F3AA6] DEFAULT ((0)),
[wFormNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eAgentCar__wForm__09035EDF] DEFAULT (''),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eAgentCar__wAgen__09F78318] DEFAULT (''),
[wAgentCode] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eAgentCar__wAgen__0AEBA751] DEFAULT (''),
[wAgentCode_Old] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eAgentCar__wAgen__0BDFCB8A] DEFAULT (''),
[wMainCardCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eAgentCar__wMain__0CD3EFC3] DEFAULT (''),
[wCardCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eAgentCar__wCard__0DC813FC] DEFAULT (''),
[wCardNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eAgentCar__wCard__0EBC3835] DEFAULT (''),
[wCName_First] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eAgentCar__wCNam__0FB05C6E] DEFAULT (''),
[wCName_Last] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eAgentCar__wCNam__10A480A7] DEFAULT (''),
[wEName_First] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eAgentCar__wENam__1198A4E0] DEFAULT (''),
[wEName_Last] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eAgentCar__wENam__128CC919] DEFAULT (''),
[wNameOnCard] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eAgentCar__wName__1380ED52] DEFAULT (''),
[wGender] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eAgentCar__wGend__1475118B] DEFAULT ('M'),
[wBirthDay] [date] NOT NULL,
[wTelCountryCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eAgentCar__wTelC__156935C4] DEFAULT (''),
[wTelNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eAgentCar__wTelN__165D59FD] DEFAULT (''),
[wCreditAmt] [numeric] (22, 2) NOT NULL CONSTRAINT [DF__eAgentCar__wCred__17517E36] DEFAULT ((0)),
[wCardCollection] [int] NOT NULL CONSTRAINT [DF__eAgentCar__wCard__1845A26F] DEFAULT ((0)),
[wIdNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wApplicationType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eAgentCar__wAppl__1939C6A8] DEFAULT ('A'),
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eAgentCar__wCurD__1A2DEAE1] DEFAULT ([dbo].[fnUTC8Now]()),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eAgentCar__wUpdD__1B220F1A] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eAgentCardApplication] ADD CONSTRAINT [PK_eAgentCardApplication] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
