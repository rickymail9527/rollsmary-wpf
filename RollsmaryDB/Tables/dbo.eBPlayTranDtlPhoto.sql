CREATE TABLE [dbo].[eBPlayTranDtlPhoto]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wBPlayTranDtlRID] [bigint] NOT NULL,
[wSeqNo] [int] NOT NULL,
[wPhoto] [varbinary] (max) NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eBPlayTra__wStat__27BCF029] DEFAULT ('O'),
[wUpdBy] [bigint] NOT NULL CONSTRAINT [DF__eBPlayTra__wUpdB__09C96D33] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eBPlayTra__wUpdD__2D52A092] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [dbo].[eBPlayTranDtlPhoto] ADD CONSTRAINT [PK_eBPlayTranDtlPhoto] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
