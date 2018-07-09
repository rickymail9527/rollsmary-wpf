CREATE TABLE [dbo].[eAgentMDOtherInfo]
(
[RowID] [bigint] NOT NULL,
[wRefRID] [bigint] NOT NULL,
[wCategory] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeq] [int] NOT NULL,
[wStartDateTime] [datetime2] NULL,
[wEndDateTime] [datetime2] NULL,
[wOtherComp] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCode] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wOperateTopAmt] [numeric] (18, 4) NOT NULL,
[wOperateAvgAmt] [numeric] (18, 4) NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRollingYearAmt] [numeric] (22, 4) NOT NULL,
[wDetailRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDetailValue] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCreditAmt] [numeric] (18, 4) NOT NULL,
[wOutstandingAmt] [numeric] (18, 4) NOT NULL,
[wCreditDate] [date] NULL,
[wCreditDay] [int] NOT NULL,
[wCreditItem] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFollowBy] [bigint] NOT NULL,
[wOtherCasino] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eAgentMDOtherInfo] ADD CONSTRAINT [PK_eAgentMDOtherInfo] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
