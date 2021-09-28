CREATE TABLE [dbo].[eDeptNotification]
(
[RowID] [bigint] NOT NULL,
[wFunctionCd] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRefNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRefRid] [bigint] NOT NULL,
[wRefTable] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFmDeptRid] [bigint] NOT NULL,
[wToDeptRid] [bigint] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eDeptNoti__wStat__7D91AC33] DEFAULT ('O'),
[wData] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eDeptNoti__wCurD__7E85D06C] DEFAULT ([dbo].[fnUTC8Now]()),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eDeptNoti__wUpdD__7F79F4A5] DEFAULT ([dbo].[fnUTC8Now]()),
[wUpdBy] [bigint] NOT NULL,
[wCreateBy] [bigint] NOT NULL,
[wToCompNo] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eDeptNotification_wFmCompNo] DEFAULT (''),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eDeptNotification_wCageCodeIn] DEFAULT (''),
[wCounter] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eDeptNotification_wCounter] DEFAULT ((1))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eDeptNotification] ADD CONSTRAINT [PK_eDeptNotification] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eDeptNotification01] ON [dbo].[eDeptNotification] ([wToDeptRid], [wToCompNo], [wAgentCodeIn]) ON [OLTP_IFG]
GO
