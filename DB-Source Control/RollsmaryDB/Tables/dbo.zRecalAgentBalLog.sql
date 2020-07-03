CREATE TABLE [dbo].[zRecalAgentBalLog]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCurDateTime] [datetime2] NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__zRecalAge__wAgen__4DD942C7] DEFAULT (''),
[wCompNo] [int] NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__zRecalAge__wCurr__4ECD6700] DEFAULT (N'HKD'),
[wStoreCashChip] [numeric] (18, 6) NOT NULL CONSTRAINT [DF__zRecalAge__wStor__4FC18B39] DEFAULT ((0)),
[wMthInterestAmt] [numeric] (18, 6) NULL CONSTRAINT [DF__zRecalAge__wMthI__50B5AF72] DEFAULT ((0)),
[wCapitalAmt] [numeric] (18, 6) NULL CONSTRAINT [DF__zRecalAge__wCapi__51A9D3AB] DEFAULT ((0)),
[wForeignCapitalAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__zRecalAge__wFore__529DF7E4] DEFAULT ((0)),
[wFreezeAmt] [numeric] (18, 6) NULL CONSTRAINT [DF__zRecalAge__wFree__53921C1D] DEFAULT ((0)),
[wYellowAmt] [numeric] (18, 6) NULL CONSTRAINT [DF__zRecalAge__wYell__54864056] DEFAULT ((0)),
[wOperateAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__zRecalAge__wOper__557A648F] DEFAULT ((0)),
[wHoldChipAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__zRecalAge__wHold__566E88C8] DEFAULT ((0)),
[wStoreChip] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__zRecalAge__wStor__5762AD01] DEFAULT ((0)),
[wChip_Store] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__zRecalAge__wChip__5856D13A] DEFAULT ((0)),
[wChip_Win] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__zRecalAge__wChip__594AF573] DEFAULT ((0)),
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
