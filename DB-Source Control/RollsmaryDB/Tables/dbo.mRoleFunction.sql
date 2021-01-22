CREATE TABLE [dbo].[mRoleFunction]
(
[wRoleRid] [bigint] NOT NULL CONSTRAINT [DF__mRoleFunc__wRole__4FA94F44] DEFAULT ((0)),
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRoleCd] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFunctionCd] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wActionType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mRoleFunc__wStat__509D737D] DEFAULT ('T'),
[wCrtBy] [bigint] NULL,
[wCrtDt] [datetime2] NULL CONSTRAINT [DF__mRoleFunc__wCrtD__519197B6] DEFAULT ([dbo].[fnUTC8Now]()),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mRoleFunc__wUpdD__5285BBEF] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mRoleFunction] ADD CONSTRAINT [PK_mRoleFunction] PRIMARY KEY CLUSTERED  ([wRoleRid], [wFunctionCd], [wActionType]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_mRoleFunction01] ON [dbo].[mRoleFunction] ([wFunctionCd], [wActionType]) INCLUDE ([wRoleRid], [wStatus]) ON [OLTP_IFG]
GO
