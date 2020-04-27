CREATE TABLE [dbo].[eSettleItemDrinkSet]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSettleIt__wCurr__130BEC06] DEFAULT (''),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSettleIt__wAgen__1400103F] DEFAULT (''),
[wShareGrp] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSettleIt__wShar__14F43478] DEFAULT (''),
[wDefaultPoint] [decimal] (18, 4) NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSettleIt__wStat__15E858B1] DEFAULT ('C'),
[wIsDivestment] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSettleIt__wIsDi__16DC7CEA] DEFAULT ('N'),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_eSettleItemDrinkSet_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()),
[wCrtDt] [datetime2] NOT NULL CONSTRAINT [DF_eSettleItemDrinkSet_wCrtDt] DEFAULT ([dbo].[fnUTC8Now]()),
[wTerminationDate] [datetime2] NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleItemDrinkSet_wCageCodeIn] DEFAULT (''),
[wDefaultCommRate] [decimal] (18, 4) NOT NULL CONSTRAINT [DF__eSettleIt__wDefa__3E638BBB] DEFAULT ((0)),
[wRollTypeCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSettleIt__wRoll__380B93E7] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eSettleItemDrinkSet] ADD CONSTRAINT [PK_eSettleItemDrinkSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
