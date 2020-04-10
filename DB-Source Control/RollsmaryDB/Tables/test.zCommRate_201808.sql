CREATE TABLE [test].[zCommRate_201808]
(
[wCompNo] [int] NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRollTypeCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPlayType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLvlAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCommRate] [decimal] (18, 6) NULL,
[wDrinkRate] [decimal] (18, 6) NULL,
[wIsRewards] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
