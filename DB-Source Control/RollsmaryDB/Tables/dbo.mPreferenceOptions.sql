CREATE TABLE [dbo].[mPreferenceOptions]
(
[RowID] [bigint] NOT NULL,
[wPreferenceCd] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wParentCd] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsTextInput] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAcceptMultiple] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsOthers] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wEName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [int] NOT NULL CONSTRAINT [DF_mPreferenceOptions_wSeqNo] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mPreferenceOptions_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wIsNegative] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mPreferenceOptions_wIsNegative] DEFAULT ('N')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mPreferenceOptions] ADD CONSTRAINT [PK_mPreferenceOptions] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
