CREATE TABLE [dbo].[mServiceCounterContact]
(
[RowID] [bigint] NOT NULL,
[wSeriverCounterRid] [bigint] NOT NULL,
[wDepartmentCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wContactType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTel] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wEmail] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsUsingApp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mServiceCounterContact_wIsUsingApp] DEFAULT ('Y'),
[wSeqNo] [int] NOT NULL CONSTRAINT [DF_mServiceCounterContact_wSeqNo] DEFAULT ((1)),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mServiceCounterContact] ADD CONSTRAINT [PK_mServiceCounterContact] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mServiceCounterContact] ADD CONSTRAINT [FK_mServiceCounterContact_mServiceCounter] FOREIGN KEY ([wSeriverCounterRid]) REFERENCES [dbo].[mServiceCounter] ([RowID])
GO
