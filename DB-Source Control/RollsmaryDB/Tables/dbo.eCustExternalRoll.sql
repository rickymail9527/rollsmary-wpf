CREATE TABLE [dbo].[eCustExternalRoll]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wDate] [date] NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCustExternalRoll_wShift] DEFAULT ('4'),
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF_eCustExternalRoll_wCurDateTime] DEFAULT ([dbo].[fnUTC8Now]()),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCustExternalRoll_wAgentCodeIn] DEFAULT (''),
[wCustomerRid] [bigint] NOT NULL CONSTRAINT [DF_eCustExternalRoll_wCustomerRid] DEFAULT ((0)),
[wRollTranRid] [bigint] NOT NULL CONSTRAINT [DF_eCustExternalRoll_wRollTranRid] DEFAULT ((0)),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCustExternalRoll_wCurrCode] DEFAULT ('HKD'),
[wTotRollingAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustExternalRoll_wTotRollingAmt] DEFAULT ((0)),
[wTotWinLoss] [numeric] (18, 4) NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSysStage] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_eCustExternalRoll_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eCustExternalRoll] ADD CONSTRAINT [PK_eCustExternalRoll] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
