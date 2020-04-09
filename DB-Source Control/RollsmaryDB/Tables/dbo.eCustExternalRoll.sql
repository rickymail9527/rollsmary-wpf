CREATE TABLE [dbo].[eCustExternalRoll]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wDate] [date] NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCustExte__wShif__2085E2B5] DEFAULT ('4'),
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eCustExte__wCurD__217A06EE] DEFAULT ([dbo].[fnUTC8Now]()),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCustExte__wAgen__226E2B27] DEFAULT (''),
[wCustomerRid] [bigint] NOT NULL CONSTRAINT [DF__eCustExte__wCust__23624F60] DEFAULT ((0)),
[wRollTranRid] [bigint] NOT NULL CONSTRAINT [DF__eCustExte__wRoll__24567399] DEFAULT ((0)),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCustExte__wCurr__254A97D2] DEFAULT ('HKD'),
[wTotRollingAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCustExte__wTotR__263EBC0B] DEFAULT ((0)),
[wTotWinLoss] [numeric] (18, 4) NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSysStage] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eCustExte__wUpdD__2732E044] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eCustExternalRoll] ADD CONSTRAINT [PK_eCustExternalRoll] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
