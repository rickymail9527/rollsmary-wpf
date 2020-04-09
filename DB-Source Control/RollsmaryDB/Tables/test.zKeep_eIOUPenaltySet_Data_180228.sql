CREATE TABLE [test].[zKeep_eIOUPenaltySet_Data_180228]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__zKeep_eIO__wCurD__74BED115] DEFAULT ([dbo].[fnUTC8Now]()),
[wAgentCodeIn_Group] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn_Share] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCreditDay_Share] [int] NULL CONSTRAINT [DF__zKeep_eIO__wCred__75B2F54E] DEFAULT ((0)),
[wPenaltyRate_Share] [numeric] (18, 4) NULL CONSTRAINT [DF__zKeep_eIO__wPena__76A71987] DEFAULT ((0)),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCreditDay] [int] NULL CONSTRAINT [DF__zKeep_eIO__wCred__779B3DC0] DEFAULT ((0)),
[wPenaltyRate] [numeric] (18, 4) NULL CONSTRAINT [DF__zKeep_eIO__wPena__788F61F9] DEFAULT ((0)),
[wType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__zKeep_eIO__wUpdD__79838632] DEFAULT ([dbo].[fnUTC8Now]()),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eIOUPenaltySet_wCurrCode] DEFAULT (''),
[wRollSource] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eIOUPenaltySet_wRollSource] DEFAULT ('')
) ON [OLTP_DFG]
GO
