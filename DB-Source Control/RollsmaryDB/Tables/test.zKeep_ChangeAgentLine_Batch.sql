CREATE TABLE [test].[zKeep_ChangeAgentLine_Batch]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wAgentCode] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPrefixOld] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPrefixNew] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wChgUpperTo] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wEffYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsExcludeLineGrp] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsExcludeCurrent] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPreview] [nvarchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRtn] [int] NULL CONSTRAINT [DF__zKeep_Chan__wRtn__2D982715] DEFAULT (''),
[wErrMessage] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__zKeep_Cha__wErrM__2E8C4B4E] DEFAULT (''),
[wStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [test].[zKeep_ChangeAgentLine_Batch] ADD CONSTRAINT [PK__zKeep_Ch__FFEE74511FC3B64E] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
