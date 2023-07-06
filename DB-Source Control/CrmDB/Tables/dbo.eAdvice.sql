CREATE TABLE [dbo].[eAdvice]
(
[RowID] [bigint] NOT NULL,
[wAim] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDate] [date] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wReceivedBy] [bigint] NOT NULL,
[wReceivedDeptCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSubType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAdviceStatus] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wContent] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAdvice_wStatus] DEFAULT ('A'),
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wIsHighPriority] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAdvice_wIsHighPirority] DEFAULT ('N'),
[wRefNo] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAdvice_wRefNo] DEFAULT (''),
[wDealDt] [datetime2] NOT NULL CONSTRAINT [DF__eAdvice__wDealDt__7D260131] DEFAULT (''),
[wFollowBy] [bigint] NOT NULL CONSTRAINT [DF__eAdvice__wFollow__699409D0] DEFAULT ((0)),
[wClosedDt] [datetime2] NOT NULL DEFAULT ('')
)
GO
ALTER TABLE [dbo].[eAdvice] ADD CONSTRAINT [PK_eAdvice] PRIMARY KEY CLUSTERED ([RowID])
GO
CREATE NONCLUSTERED INDEX [PI_eAdvice_01] ON [dbo].[eAdvice] ([wAgentCodeIn])
GO
