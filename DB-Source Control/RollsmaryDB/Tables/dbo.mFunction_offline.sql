CREATE TABLE [dbo].[mFunction_offline]
(
[wFunctionCd] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wParentCd] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wNamespace] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wActionType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mFunction__wStat__508B9240] DEFAULT ('N'),
[wDllName] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSort] [int] NULL,
[wChkStaffCard] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mFunction__wChkS__517FB679] DEFAULT ('N'),
[wChkActionCode] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mFunction__wChkA__5273DAB2] DEFAULT ('N'),
[wChkAuthStaffCard] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mFunction__wChkA__5367FEEB] DEFAULT ('N'),
[wChkAuthActionCode] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mFunction__wChkA__545C2324] DEFAULT ('N'),
[wChkIVR] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mFunction__wChkI__5550475D] DEFAULT ('N'),
[wIsKeepLog] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mFunction__wIsKe__56446B96] DEFAULT ('N'),
[wReqAgentLock] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mFunction__wReqA__57388FCF] DEFAULT ('N'),
[wDesc] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mFunction_offline] ADD CONSTRAINT [PK_mFunction_offline] PRIMARY KEY CLUSTERED  ([wFunctionCd], [wActionType]) ON [OLTP_DFG]
GO
