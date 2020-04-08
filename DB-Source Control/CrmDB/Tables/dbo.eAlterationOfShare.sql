CREATE TABLE [dbo].[eAlterationOfShare]
(
[RowID] [bigint] NOT NULL,
[wDate] [date] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRegionCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wReasonOfAlteration] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wActionCode] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wNumberOfSharesChanged] [numeric] (18, 2) NOT NULL,
[wCurrentShares] [numeric] (18, 2) NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wHandler] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eAlterationOfShare] ADD CONSTRAINT [PK_eAlterationOfShare] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
