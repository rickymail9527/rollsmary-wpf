CREATE TABLE [dbo].[ReferrerCommSetDtl]
(
[RowID] [bigint] NOT NULL,
[ProgramGroupRID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_ReferrerCommSetDtl_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[RangeStart] [int] NOT NULL CONSTRAINT [DF_ReferrerCommSetDtl_RangeStart] DEFAULT ((0)),
[RangeEnd] [int] NOT NULL CONSTRAINT [DF_ReferrerCommSetDtl_RangeEnd] DEFAULT ((0)),
[CommRate] [numeric] (12, 6) NOT NULL CONSTRAINT [DF_ReferrerCommSetDtl_CommRate] DEFAULT ((0)),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ReferrerCommSetDtl_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_ReferrerCommSetDtl_UpdBy] DEFAULT ((1000000000)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_ReferrerCommSetDtl_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[ReferrerCommSetDtl] ADD CONSTRAINT [PK_ReferrerCommSetDtl] PRIMARY KEY CLUSTERED ([RowID])
GO
