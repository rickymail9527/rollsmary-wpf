CREATE TABLE [dbo].[mVendor]
(
[RowID] [bigint] NOT NULL,
[wCName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wEName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAddress] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTel] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NULL,
[wGracePeriod] [int] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mVendor_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
)
GO
ALTER TABLE [dbo].[mVendor] ADD CONSTRAINT [PK_mVendor] PRIMARY KEY CLUSTERED ([RowID])
GO
