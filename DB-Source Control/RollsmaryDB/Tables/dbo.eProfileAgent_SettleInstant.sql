CREATE TABLE [dbo].[eProfileAgent_SettleInstant]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSetType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRegionGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRollTypeCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGradeType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTreatmentGrade] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_eProfileAgent_SettleInstant_wCashComm_Grade] DEFAULT (''),
[wComm_Base] [numeric] (18, 4) NULL CONSTRAINT [DF_eProfileAgent_SettleInstant_wCashComm_Base] DEFAULT ((0)),
[wPoint_Base] [numeric] (18, 4) NULL CONSTRAINT [DF_eProfileAgent_SettleInstant_wCashPoint_Base] DEFAULT ((0)),
[wComm_Adj] [numeric] (18, 4) NULL CONSTRAINT [DF_eProfileAgent_SettleInstant_wCashComm_Adj] DEFAULT ((0)),
[wPoint_Adj] [numeric] (18, 4) NULL CONSTRAINT [DF_eProfileAgent_SettleInstant_wCashPoint_Adj] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eProfileAgent_SettleInstant_wStatus] DEFAULT ('A'),
[wCreateDt] [datetime2] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wTerminateDt] [datetime2] NULL CONSTRAINT [DF_eProfileAgent_SettleInstant_wTerminateDt] DEFAULT ([dbo].[fnUTC8Now]()),
[wUpdBy] [bigint] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eProfileAgent_SettleInstant] ADD CONSTRAINT [PK_eProfileAgent_SettleInstant] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
