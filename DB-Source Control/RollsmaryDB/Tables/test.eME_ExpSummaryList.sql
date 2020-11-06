CREATE TABLE [test].[eME_ExpSummaryList]
(
[wKey] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRID] [bigint] NOT NULL,
[wPriority] [smallint] NULL,
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRecordRID] [bigint] NULL,
[wCompNo] [int] NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentCode] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFxRateLocalToHKD_Exp_OrgTran] [numeric] (12, 6) NULL CONSTRAINT [DF__eME_ExpSu__wFxRa__51572FF5] DEFAULT ((0)),
[wFxRateLocalToHKD_Exp] [numeric] (12, 6) NULL CONSTRAINT [DF__eME_ExpSu__wFxRa__524B542E] DEFAULT ((0)),
[wExpirePeriod] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wExpShare_Org] [numeric] (18, 4) NULL CONSTRAINT [DF__eME_ExpSu__wExpS__533F7867] DEFAULT ((0)),
[wExpNonShare_Org] [numeric] (18, 4) NULL CONSTRAINT [DF__eME_ExpSu__wExpN__54339CA0] DEFAULT ((0)),
[wExpShare] [numeric] (18, 4) NULL CONSTRAINT [DF__eME_ExpSu__wExpS__5527C0D9] DEFAULT ((0)),
[wExpNonShare] [numeric] (18, 4) NULL CONSTRAINT [DF__eME_ExpSu__wExpN__561BE512] DEFAULT ((0)),
[wExpShareSettle] [numeric] (18, 4) NULL CONSTRAINT [DF__eME_ExpSu__wExpS__5710094B] DEFAULT ((0)),
[wExpNonShareSettle] [numeric] (18, 4) NULL CONSTRAINT [DF__eME_ExpSu__wExpN__58042D84] DEFAULT ((0)),
[wExpShareRemain] [numeric] (18, 4) NULL CONSTRAINT [DF__eME_ExpSu__wExpS__58F851BD] DEFAULT ((0)),
[wExpNonShareRemain] [numeric] (18, 4) NULL CONSTRAINT [DF__eME_ExpSu__wExpN__59EC75F6] DEFAULT ((0)),
[wExpShareRemain_Final] [numeric] (18, 4) NULL CONSTRAINT [DF__eME_ExpSu__wExpS__5AE09A2F] DEFAULT ((0)),
[wExpNonShareRemain_Final] [numeric] (18, 4) NULL CONSTRAINT [DF__eME_ExpSu__wExpN__5BD4BE68] DEFAULT ((0)),
[wDrinkGrp] [int] NULL,
[wExpGroup] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSubCard] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFreeExp] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eME_ExpSu__wFree__5CC8E2A1] DEFAULT ('N'),
[wFxRateRMB] [numeric] (12, 6) NULL CONSTRAINT [DF__eME_ExpSu__wFxRa__5DBD06DA] DEFAULT ((0)),
[wFxRateHKD] [numeric] (12, 6) NULL CONSTRAINT [DF__eME_ExpSu__wFxRa__5EB12B13] DEFAULT ((0)),
[wSettleCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSettleRID] [bigint] NULL,
[wExpTypeDeductPriority] [smallint] NULL,
[wLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [test].[eME_ExpSummaryList] ADD CONSTRAINT [PK_eME_ExpSummaryList] PRIMARY KEY NONCLUSTERED  ([wKey], [wRID]) ON [OLTP_DFG]
GO
