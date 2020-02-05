CREATE TABLE [dbo].[mPersonTravelDoc]
(
[RowID] [bigint] NOT NULL,
[wPersonRID] [bigint] NOT NULL,
[wIDType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIDNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIssueAt] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wExpiryDate] [date] NULL,
[wRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wRefRID] [bigint] NOT NULL CONSTRAINT [DF__mPersonTr__wRefR__4C9641C1] DEFAULT ((-1)),
[wEnglishPinyin] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mPersonTravelDoc_wEnglishPinyin] DEFAULT ('')
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mPersonTravelDoc] ADD CONSTRAINT [PK_mPersonTravelDoc] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_mPersonTravelDoc_01] ON [dbo].[mPersonTravelDoc] ([wPersonRID]) ON [CRM_DATA]
GO
