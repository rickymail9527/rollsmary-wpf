CREATE TABLE [dbo].[mFunction_offline]
(
[wFunctionCd] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wParentCd] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wNamespace] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wActionType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mFunction__wStat__24F8BF73] DEFAULT ('N'),
[wDllName] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSort] [int] NULL,
[wChkStaffCard] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mFunction__wChkS__25ECE3AC] DEFAULT ('N'),
[wChkActionCode] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mFunction__wChkA__26E107E5] DEFAULT ('N'),
[wChkAuthStaffCard] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mFunction__wChkA__27D52C1E] DEFAULT ('N'),
[wChkAuthActionCode] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mFunction__wChkA__28C95057] DEFAULT ('N'),
[wChkIVR] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mFunction__wChkI__29BD7490] DEFAULT ('N'),
[wIsKeepLog] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mFunction__wIsKe__2AB198C9] DEFAULT ('N'),
[wReqAgentLock] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mFunction__wReqA__2BA5BD02] DEFAULT ('N'),
[wDesc] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mFunction_offline] ADD CONSTRAINT [PK_mFunction_offline] PRIMARY KEY CLUSTERED  ([wFunctionCd], [wActionType]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'INSERT/UPDATE/DELETE/PRINT/PREVIEW/UPDATEPRINT', 'SCHEMA', N'dbo', 'TABLE', N'mFunction_offline', 'COLUMN', N'wActionType'
GO
