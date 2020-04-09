CREATE TABLE [dbo].[mOperateCompDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wOperateCompRID] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NULL CONSTRAINT [DF__mOperateC__wCurD__5DD7730A] DEFAULT ([dbo].[fnUTC8Now]()),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mOperateC__wCNam__5ECB9743] DEFAULT (''),
[wTelSMS] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wShare] [numeric] (18, 4) NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTerminatedDatetime] [datetime2] NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mOperateC__wUpdD__5FBFBB7C] DEFAULT ([dbo].[fnUTC8Now]()),
[wCreateDateTime] [datetime2] NULL,
[wIsSMSShowAgent] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mOperateC__wIsSM__60B3DFB5] DEFAULT ('N'),
[wIsSMSShowAllRatio] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mOperateC__wIsSM__61A803EE] DEFAULT ('N'),
[wIsManagement] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mOperateC__wIsMa__629C2827] DEFAULT ('N'),
[wUseAppNotify] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mOperateC__wUseA__63904C60] DEFAULT ('N'),
[wSendSMS] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mOperateC__wSend__64847099] DEFAULT ('Y')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mOperateCompDtl] ADD CONSTRAINT [mOperateCompDtl_pk] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
