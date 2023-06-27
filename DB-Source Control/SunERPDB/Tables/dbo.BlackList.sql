CREATE TABLE [dbo].[BlackList]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_BlackList_RowID] DEFAULT ((0)),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_BlackList_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[BlackListName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NOT NULL CONSTRAINT [DF_BlackList_BlackListName] DEFAULT (''),
[BlackListTransliterate] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_BlackList_BlackListTransliterate] DEFAULT (''),
[Nationality] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_BlackList_Nationality] DEFAULT (''),
[BirthDate] [date] NULL,
[IDTypeName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_BlackList_IDTypeName] DEFAULT (''),
[IDNo] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL CONSTRAINT [DF_BlackList_IDNo] DEFAULT (''),
[BlackListType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_BlackList_BlackListType] DEFAULT (''),
[BlackListCompNo] [int] NOT NULL CONSTRAINT [DF_BlackList_BlackListCompNo] DEFAULT ((0)),
[ProhibitEndDate] [date] NULL CONSTRAINT [DF_BlackList_ProhibitEndDate] DEFAULT ('2099-12-31'),
[Remark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_BlackList_Remark] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_BlackList_RecStatus] DEFAULT (''),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_BlackList_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL,
[RefRID] [bigint] NULL,
[BatchNo] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
)
GO
ALTER TABLE [dbo].[BlackList] ADD CONSTRAINT [PK_BlackList] PRIMARY KEY CLUSTERED ([RowID])
GO
