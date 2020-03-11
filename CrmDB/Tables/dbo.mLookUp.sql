CREATE TABLE [dbo].[mLookUp]
(
[wType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCode] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wParentCode] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mLookUpNew_wParentCode] DEFAULT (''),
[wLangCd] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mLookUpNew_wLangCd] DEFAULT ('zh-tw'),
[wSeqNo] [smallint] NOT NULL CONSTRAINT [DF_mLookUpNew_wSeqNo] DEFAULT ((1)),
[wTitle] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mLookUpNew_wTitle] DEFAULT (''),
[wDescr] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mLookUpNew_wDescr] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mLookUpNew_wStatus] DEFAULT ('A'),
[wCanEdit] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mLookUpNew_wCanEdit] DEFAULT ('N'),
[wCanSelect] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mLookUpNew_wCanSelect] DEFAULT ('Y'),
[wCrtBy] [bigint] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mLookUp] ADD CONSTRAINT [PK_mLookUpNew] PRIMARY KEY CLUSTERED  ([wType], [wCode], [wParentCode], [wLangCd]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_mLookUp_01] ON [dbo].[mLookUp] ([wType], [wCode], [wLangCd]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_mLookUp_02] ON [dbo].[mLookUp] ([wType], [wCode], [wParentCode], [wLangCd]) ON [CRM_DATA]
GO
