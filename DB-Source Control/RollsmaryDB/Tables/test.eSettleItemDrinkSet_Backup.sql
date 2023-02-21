CREATE TABLE [test].[eSettleItemDrinkSet_Backup]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleItemDrinkSet_Backup_wCurrCode] DEFAULT (''),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleItemDrinkSet_Backup_wAgentCodeIn] DEFAULT (''),
[wShareGrp] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleItemDrinkSet_Backup_wShareGrp] DEFAULT (''),
[wDefaultPoint] [decimal] (18, 4) NOT NULL CONSTRAINT [DF_eSettleItemDrinkSet_Backup_wDefaultPoint] DEFAULT ((0)),
[wDefaultCommRate] [decimal] (18, 4) NOT NULL CONSTRAINT [DF_eSettleItemDrinkSet_Backup_wDefaultCommRate] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleItemDrinkSet_Backup_wStatus] DEFAULT ('C'),
[wIsDivestment] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleItemDrinkSet_Backup_wIsDivestment] DEFAULT ('N'),
[wCrtDt] [datetime2] NOT NULL CONSTRAINT [DF_eSettleItemDrinkSet_Backup_wCrtDt] DEFAULT ([dbo].[fnUTC8Now]()),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_eSettleItemDrinkSet_Backup_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()),
[wTerminationDate] [datetime2] NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSettleItemDrinkSet_Backup_wCageCodeIn] DEFAULT (''),
[wRollTypeCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eSettleIt__wRoll__6E67A498] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [test].[eSettleItemDrinkSet_Backup] ADD CONSTRAINT [PK_eSettleItemDrinkSet_Backup] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
