CREATE TABLE [dbo].[mTelebetComp]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompanyCode] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompanyName] [nvarchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompTel] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsUnlimit] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mTelebetComp_wIsUnlimit] DEFAULT ('N'),
[wGameOpUserIdPreFix] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mTelebetComp_wGameOpUserIdPreFix] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mTelebetComp] ADD CONSTRAINT [PK_mTelebetComp] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
