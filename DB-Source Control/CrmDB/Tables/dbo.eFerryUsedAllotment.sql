CREATE TABLE [dbo].[eFerryUsedAllotment]
(
[RowID] [bigint] NOT NULL,
[wSvCtrCd] [bigint] NOT NULL,
[wTicketNo] [bigint] NOT NULL,
[wValidDate] [date] NOT NULL,
[wTicketType] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRouteID] [bigint] NOT NULL,
[wClassCd] [nchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmt] [numeric] (18, 2) NOT NULL,
[wStatus] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [nchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eFerryUsedAllotment] ADD CONSTRAINT [PK_eFerryUsedAllotment] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
EXEC sp_addextendedproperty N'MS_Description', N'LookUp Table, (refer to FERRY_CLASS)', 'SCHEMA', N'dbo', 'TABLE', N'eFerryUsedAllotment', 'COLUMN', N'wClassCd'
GO
EXEC sp_addextendedproperty N'MS_Description', N'refer to mRoute.ID', 'SCHEMA', N'dbo', 'TABLE', N'eFerryUsedAllotment', 'COLUMN', N'wRouteID'
GO
EXEC sp_addextendedproperty N'MS_Description', N'Voucher/Tickets Status ', 'SCHEMA', N'dbo', 'TABLE', N'eFerryUsedAllotment', 'COLUMN', N'wStatus'
GO
