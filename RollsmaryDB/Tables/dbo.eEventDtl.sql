CREATE TABLE [dbo].[eEventDtl]
(
[RowID] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wEventRid] [bigint] NOT NULL,
[wEventRuleRid] [bigint] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eEventDtl__wStat__46774CCA] DEFAULT ('A'),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eEventDtl__wUpdD__4B3C01E7] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eEventDtl] ADD CONSTRAINT [PK__eEventDt__FFEE7451B1D481CB] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
