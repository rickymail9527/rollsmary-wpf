CREATE TABLE [dbo].[mShow]
(
[RowID] [bigint] NOT NULL,
[wName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wVenue] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStartDate] [date] NOT NULL,
[wEndDate] [date] NOT NULL,
[wShowCatCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsExtraName] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPerformanceArea] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mShow_wPerformanceArea_1] DEFAULT (''),
[wIsFullDay] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wContent] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPerformanceDt] [datetime2] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [int] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wSupplier] [bigint] NOT NULL CONSTRAINT [DF_mShow_wSupplier_1] DEFAULT ((-1)),
[wHaveTicket] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mShow_wHaveTicket] DEFAULT ('N')
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mShow] ADD CONSTRAINT [PK_mShow] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
