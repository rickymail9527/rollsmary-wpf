CREATE TABLE [dbo].[eSettleItemDrinkSet]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleItemDrinkSet_wCurrCode] DEFAULT (''),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleItemDrinkSet_wAgentCodeIn] DEFAULT (''),
[wShareGrp] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleItemDrinkSet_wShareGrp] DEFAULT (''),
[wDefaultPoint] [decimal] (18, 4) NOT NULL CONSTRAINT [DF_eSettleItemDrinkSet_wDefaultPoint] DEFAULT ((0)),
[wDefaultCommRate] [decimal] (18, 4) NOT NULL CONSTRAINT [DF_eSettleItemDrinkSet_wDefaultCommRate] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleItemDrinkSet_wStatus] DEFAULT ('C'),
[wIsDivestment] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleItemDrinkSet_wIsDivestment] DEFAULT ('N'),
[wCrtDt] [datetime2] NOT NULL CONSTRAINT [DF_eSettleItemDrinkSet_wCrtDt] DEFAULT ([dbo].[fnUTC8Now]()),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_eSettleItemDrinkSet_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()),
[wTerminationDate] [datetime2] NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleItemDrinkSet_wCageCodeIn] DEFAULT (''),
[wRollTypeCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSettleIt__wRoll__536BF79E] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eSettleItemDrinkSet] ADD CONSTRAINT [PK_eSettleItemDrinkSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'AgentLevel = 2 ', 'SCHEMA', N'dbo', 'TABLE', N'eSettleItemDrinkSet', 'COLUMN', N'wAgentCodeIn'
GO
