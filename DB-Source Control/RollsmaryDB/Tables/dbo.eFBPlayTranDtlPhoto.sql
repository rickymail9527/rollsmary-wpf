CREATE TABLE [dbo].[eFBPlayTranDtlPhoto]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wFBPlayTranDtlRID] [bigint] NOT NULL,
[wSeqNo] [int] NOT NULL,
[wPhoto] [varbinary] (max) NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eFBPlayTr__wStat__64B0EFD0] DEFAULT ('O'),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF__eFBPlayTr__wUpdB__25FB978D] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eFBPlayTr__wUpdD__556091EC] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [dbo].[eFBPlayTranDtlPhoto] ADD CONSTRAINT [PK_eFBPlayTranDtlPhoto] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
