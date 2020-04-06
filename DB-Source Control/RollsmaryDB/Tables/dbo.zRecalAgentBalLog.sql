CREATE TABLE [dbo].[zRecalAgentBalLog]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCurDateTime] [datetime2] NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__zRecalAge__wAgen__5EB05FBC] DEFAULT (''),
[wCompNo] [int] NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__zRecalAge__wCurr__5FA483F5] DEFAULT (N'HKD'),
[wStoreCashChip] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__zRecalAge__wStor__6098A82E] DEFAULT ((0)),
[wMthInterestAmt] [numeric] (18, 6) NULL CONSTRAINT [DF__zRecalAge__wMthI__618CCC67] DEFAULT ((0)),
[wCapitalAmt] [numeric] (18, 6) NULL CONSTRAINT [DF__zRecalAge__wCapi__6280F0A0] DEFAULT ((0)),
[wForeignCapitalAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__zRecalAge__wFore__637514D9] DEFAULT ((0)),
[wFreezeAmt] [numeric] (18, 6) NULL CONSTRAINT [DF__zRecalAge__wFree__64693912] DEFAULT ((0)),
[wYellowAmt] [numeric] (18, 6) NULL CONSTRAINT [DF__zRecalAge__wYell__655D5D4B] DEFAULT ((0)),
[wOperateAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__zRecalAge__wOper__66518184] DEFAULT ((0)),
[wHoldChipAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__zRecalAge__wHold__6745A5BD] DEFAULT ((0)),
[wStoreChip] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__zRecalAge__wStor__6839C9F6] DEFAULT ((0)),
[wChip_Store] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__zRecalAge__wChip__692DEE2F] DEFAULT ((0)),
[wChip_Win] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__zRecalAge__wChip__6A221268] DEFAULT ((0)),
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsUpdate] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCounter] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wGroupMarkerAmt] [numeric] (18, 4) NULL,
[wChip_S_Cash] [numeric] (18, 6) NULL,
[wChip_S_CashChip] [numeric] (18, 6) NULL,
[wChip_S_Cheque] [numeric] (18, 6) NULL,
[wChip_W_Remittance] [numeric] (18, 6) NULL,
[wChip_W_Comm] [numeric] (18, 6) NULL,
[wChip_W_Win] [numeric] (18, 6) NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[zRecalAgentBalLog] ADD CONSTRAINT [PK_zRecalAgentBalLog] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
