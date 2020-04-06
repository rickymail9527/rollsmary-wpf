CREATE TABLE [dbo].[mRoleFunction]
(
[wRoleRid] [bigint] NOT NULL CONSTRAINT [DF__mRoleFunc__wRole__5F3F01E1] DEFAULT ((0)),
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRoleCd] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFunctionCd] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wActionType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mRoleFunc__wStat__6033261A] DEFAULT ('T'),
[wCrtBy] [bigint] NULL,
[wCrtDt] [datetime2] NULL CONSTRAINT [DF__mRoleFunc__wCrtD__61274A53] DEFAULT ([dbo].[fnUTC8Now]()),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mRoleFunc__wUpdD__621B6E8C] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mRoleFunction] ADD CONSTRAINT [PK_mRoleFunction] PRIMARY KEY CLUSTERED  ([wRoleRid], [wFunctionCd], [wActionType]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_mRoleFunction01] ON [dbo].[mRoleFunction] ([wFunctionCd], [wActionType]) INCLUDE ([wRoleRid], [wStatus]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
