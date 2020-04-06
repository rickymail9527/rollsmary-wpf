CREATE TABLE [dbo].[eEvent]
(
[RowID] [bigint] NOT NULL,
[wName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eEvent__wCurDate__3CEDE290] DEFAULT ([dbo].[fnUTC8Now]()),
[wDeptRid] [bigint] NOT NULL,
[wStartDate] [datetime2] NOT NULL,
[wEndDate] [datetime2] NOT NULL,
[wGiftExpireDt] [datetime2] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eEvent__wStatus__3DE206C9] DEFAULT ('A'),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eEvent__wUpdDt__3ED62B02] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eEvent] ADD CONSTRAINT [PK__eEvent__FFEE7451CD9E4250] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
