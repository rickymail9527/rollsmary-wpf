CREATE TABLE [dbo].[eTaskSheet]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCounterRid] [bigint] NOT NULL CONSTRAINT [DF_eTaskSheet_wCounterRid] DEFAULT ((0)),
[wDeptCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDate] [date] NOT NULL,
[wTaskType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSubTaskType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsInhouse] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTaskSheet_wIsInhouse] DEFAULT ('Y'),
[wContent] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTaskSheet_wContent] DEFAULT (''),
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTaskSheet_wRemark] DEFAULT (''),
[wRelateAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTaskSheet_wRelateAgentCodeIn] DEFAULT (''),
[wRelatedType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Table_1_wRelateBookingRefNo] DEFAULT (''),
[wRelatedRid] [bigint] NULL CONSTRAINT [DF_Table_1_wRelateContactRefNo] DEFAULT ((-1)),
[wHasDoc] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTaskSheet_wHasDoc] DEFAULT ('N'),
[wTaskSheetStatus] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTaskSheet_wTaskSheetStatus] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTaskSheet_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wFollowUpDt] [datetime2] NOT NULL CONSTRAINT [DF_eTaskSheet_wFollowedDt] DEFAULT ('1900-01-01'),
[wFollowUpBy] [bigint] NOT NULL CONSTRAINT [DF_eTaskSheet_wFollowedBy] DEFAULT ((0)),
[wUsrRid] [bigint] NOT NULL CONSTRAINT [DF_eTaskSheet_wUsrRid] DEFAULT ((0))
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eTaskSheet] ADD CONSTRAINT [PK_eTaskSheet] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_eTaskSheet_02] ON [dbo].[eTaskSheet] ([wDate]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_eTaskSheet02] ON [dbo].[eTaskSheet] ([wDate]) INCLUDE ([wCompNo], [wContent], [wCounterRid], [wCrtBy], [wCrtDt], [wDeptCd], [wHasDoc], [wIsInhouse], [wRelateAgentCodeIn], [wRelatedRid], [wRelatedType], [wRemark], [wStatus], [wSubTaskType], [wTaskSheetStatus], [wTaskType], [wUpdBy], [wUpdDt], [wUsrRid]) ON [CRM_IDX]
GO
CREATE NONCLUSTERED INDEX [PI_eTaskSheet_01] ON [dbo].[eTaskSheet] ([wRelatedType], [wRelatedRid], [wStatus]) ON [CRM_IDX]
GO
