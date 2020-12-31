CREATE TABLE [dbo].[GiftSummaryTran]
(
[RowID] [bigint] NULL,
[GiftSummaryRID] [bigint] NULL,
[Qty] [int] NULL,
[ActionType] [nvarchar] (50) NULL,
[AcquiredSource] [varchar] (20) NULL,
[RecStatus] [char] (1) NULL,
[CrtTimestamp] [datetime2] NULL,
[CrtBy] [bigint] NULL,
[UpdDT] [datetime2] NULL,
[UpdBy] [bigint] NULL,
[IsUnlimited] [bit] NOT NULL,
[Remark] [nvarchar] (200) NULL
)
GO