CREATE TABLE [dbo].[AssetProjectTranSection]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_AssetProjectTranSection_RowID] DEFAULT ((0)),
[AssetRid] [bigint] NOT NULL CONSTRAINT [DF_AssetProjectTranSection_AssetRid] DEFAULT ((0)),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AssetProjectTranSection_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[LoanAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AssetProjectTranSection_LoanAgentCodeIn] DEFAULT (''),
[IOURefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AssetProjectTranSection_IOURefNo] DEFAULT ('')
)
GO
