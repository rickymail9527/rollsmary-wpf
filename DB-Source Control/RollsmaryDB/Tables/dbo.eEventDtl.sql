CREATE TABLE [dbo].[eEventDtl]
(
[RowID] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wEventRid] [bigint] NOT NULL,
[wEventRuleRid] [bigint] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eEventDtl__wStat__47009158] DEFAULT ('A'),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eEventDtl__wUpdD__47F4B591] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eEventDtl] ADD CONSTRAINT [PK__eEventDt__FFEE745192A2014E] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
