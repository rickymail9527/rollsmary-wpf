CREATE TABLE [dbo].[eBFTranTransfer]
(
[RowID] [bigint] NOT NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wLocation] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBFTranTr__wLoca__2E54DF1F] DEFAULT (''),
[wLocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wFrAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBFTranTr__wFrAg__2F490358] DEFAULT (''),
[wToAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBFTranTr__wToAg__303D2791] DEFAULT (''),
[wTotalAmt] [numeric] (18, 4) NULL CONSTRAINT [DF__eBFTranTr__wTota__31314BCA] DEFAULT ((0)),
[wPeriodCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__eBFTranTr__wCurr__32257003] DEFAULT (''),
[wIsShare] [bit] NULL CONSTRAINT [DF__eBFTranTr__wIsSh__3319943C] DEFAULT ((0)),
[wPointType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRemark] [nvarchar] (150) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eBFTranTr__wCurD__340DB875] DEFAULT ([dbo].[fnUTC8Now]()),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eBFTranTr__wUpdD__3501DCAE] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eBFTranTransfer] ADD CONSTRAINT [PK_eBFTranTransfer] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
