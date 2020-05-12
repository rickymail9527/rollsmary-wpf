CREATE TABLE [dbo].[eOperateTranStaff]
(
[RowID] [bigint] NOT NULL,
[wOperateTranDtlRID] [bigint] NOT NULL,
[wFollowBy] [bigint] NOT NULL,
[wStartDt] [datetime2] NOT NULL CONSTRAINT [DF__eOperateT__wStar__00AA174D] DEFAULT ([dbo].[fnUTC8Now]()),
[wEndDt] [datetime2] NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eOperateT__wStat__019E3B86] DEFAULT ('0'),
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__eOperateT__wUpdD__02925FBF] DEFAULT ([dbo].[fnUTC8Now]()),
[wAuthBy] [bigint] NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eOperateT__wType__131DCD43] DEFAULT ('OPERATE')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eOperateTranStaff] ADD CONSTRAINT [PK__eOperate__FFEE7451B3701252] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
