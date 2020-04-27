CREATE TABLE [dbo].[eFBPlayTranDtlPhoto]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wFBPlayTranDtlRID] [bigint] NOT NULL,
[wSeqNo] [int] NOT NULL,
[wPhoto] [varbinary] (max) NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eFBPlayTr__wStat__1A0C58A2] DEFAULT ('O'),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF__eFBPlayTr__wUpdB__1B007CDB] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eFBPlayTr__wUpdD__1BF4A114] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eFBPlayTranDtlPhoto] ADD CONSTRAINT [PK_eFBPlayTranDtlPhoto] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
