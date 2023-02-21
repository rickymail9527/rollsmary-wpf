CREATE TABLE [dbo].[eAgentLock]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eAgentLoc__wCurD__7B32CBC7] DEFAULT ([dbo].[fnUTC8Now]()),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wActionCode] [varchar] (80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wToken] [char] (36) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wExt] [int] NOT NULL,
[wFailCnt] [int] NOT NULL CONSTRAINT [DF__eAgentLoc__wFail__7C26F000] DEFAULT ((0)),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wReqLock] [bit] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eAgentLoc__wUpdD__7D1B1439] DEFAULT ([dbo].[fnUTC8Now]()),
[wHasIVR] [bit] NOT NULL CONSTRAINT [DF__eAgentLoc__wHasI__7E0F3872] DEFAULT ((0)),
[wIVRInputPwd] [varchar] (64) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIVRAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMacAddr] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wExpireDateTime] [datetime2] NULL,
[wAuthID] [bigint] NULL,
[wRemark] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMachineName] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentLock_wMachineName] DEFAULT (''),
[wFinalAuthID] [bigint] NULL
) ON [OLTP_DFG]
WITH
(
DATA_COMPRESSION = PAGE
)
GO
ALTER TABLE [dbo].[eAgentLock] ADD CONSTRAINT [PK__eAgentLo__FFEE7450D2188BA8] PRIMARY KEY NONCLUSTERED  ([RowID]) WITH (FILLFACTOR=100, DATA_COMPRESSION = PAGE) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [IdxNC_eAgentLock_02_wAgentCodeIn] ON [dbo].[eAgentLock] ([wAgentCodeIn]) WITH (FILLFACTOR=100, DATA_COMPRESSION = PAGE) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [IdxNC_eAgentLock_03_wToken] ON [dbo].[eAgentLock] ([wStatus]) WITH (FILLFACTOR=100, DATA_COMPRESSION = PAGE) ON [OLTP_IFG]
GO
CREATE CLUSTERED INDEX [IdxC_eAgentLock_01_wToken] ON [dbo].[eAgentLock] ([wToken]) WITH (DATA_COMPRESSION = PAGE) ON [OLTP_DFG]
GO
