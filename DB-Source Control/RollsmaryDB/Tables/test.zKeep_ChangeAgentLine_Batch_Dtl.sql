CREATE TABLE [test].[zKeep_ChangeAgentLine_Batch_Dtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wReferRID] [bigint] NOT NULL,
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wOldAgentCode] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wNewAgentCode] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wNewAgentCodeUpper] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPrefixOld] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wPrefixNew] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wEffYearMth] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdSettleItemSet] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wActiveAgentOnly] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wIsExcludeLineGrp] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPreview] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCode_DefaultFormat] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wAgentNewGroupNo] [nvarchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRtn] [int] NULL CONSTRAINT [DF__zKeep_Chan__wRtn__3168B7F9] DEFAULT (''),
[wErrMessage] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__zKeep_Cha__wErrM__325CDC32] DEFAULT (''),
[wStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [test].[zKeep_ChangeAgentLine_Batch_Dtl] ADD CONSTRAINT [PK__zKeep_Ch__FFEE7451EF256682] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
