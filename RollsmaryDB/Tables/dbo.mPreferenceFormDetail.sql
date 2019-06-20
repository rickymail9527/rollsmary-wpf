CREATE TABLE [dbo].[mPreferenceFormDetail]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wReferRid] [bigint] NOT NULL,
[wType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCode] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSeqNo] [smallint] NULL CONSTRAINT [DF__mPreferen__wSeqN__47FED732] DEFAULT ((0)),
[wSelected] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mPreferen__wSele__48F2FB6B] DEFAULT ('N'),
[wDesc] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mPreferen__wUpdD__55B597A7] DEFAULT ([dbo].[fnUTC8Now]()),
[wTitle] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDescr] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mPreferenceFormDetail] ADD CONSTRAINT [mPreferenceFormDetail_pk] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
