CREATE TABLE [dbo].[mOperateCompDtl]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wOperateCompRID] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NULL CONSTRAINT [DF__mOperateC__wCurD__3548C815] DEFAULT ([dbo].[fnUTC8Now]()),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__tmp_ms_xx__wCNam__375E5B15] DEFAULT (''),
[wTelSMS] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wShare] [numeric] (18, 4) NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTerminatedDatetime] [datetime2] NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mOperateC__wUpdD__37311087] DEFAULT ([dbo].[fnUTC8Now]()),
[wCreateDateTime] [datetime2] NULL,
[wIsSMSShowAgent] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_mOperateCompDtl_wIsSMSShowAgent] DEFAULT ('N'),
[wIsSMSShowAllRatio] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_mOperateCompDtl_wIsSMSShowAllRatio] DEFAULT ('N'),
[wIsManagement] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_mOperateCompDtl_wIsManagement] DEFAULT ('N'),
[wUseAppNotify] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mOperateC__wUseA__39BBA4D3] DEFAULT ('N'),
[wSendSMS] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__tmp_ms_xx__wSend__3C231032] DEFAULT ('Y')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mOperateCompDtl] ADD CONSTRAINT [mOperateCompDtl_pk] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
