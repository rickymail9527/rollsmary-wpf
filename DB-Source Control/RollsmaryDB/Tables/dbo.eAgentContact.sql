CREATE TABLE [dbo].[eAgentContact]
(
[RowID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wDeptRid] [bigint] NOT NULL,
[wTeamRid] [bigint] NOT NULL,
[wContactMethod] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__RG_Recove__wCont__40DDA3AE] DEFAULT (''),
[wContactPersonRid] [bigint] NOT NULL,
[wContactNumber] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__RG_Recove__wCont__41D1C7E7] DEFAULT (''),
[wContactLocation] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__RG_Recove__wCont__42C5EC20] DEFAULT (''),
[wContactDateTime] [datetime2] NOT NULL,
[wContactContent] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTeamShare] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDeptShare] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__RG_Recove__wRema__43BA1059] DEFAULT (''),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentContact_wStatus] DEFAULT ('A'),
[wContactCategory] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentContact_wContactCategory] DEFAULT (''),
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentContact_wCurrCode] DEFAULT (''),
[wExpenseAmt] [decimal] (18, 4) NOT NULL CONSTRAINT [DF_eAgentContact_wExpenseAmt] DEFAULT ((0)),
[wCrtBy] [bigint] NOT NULL CONSTRAINT [DF_eAgentContact_wCrtBy] DEFAULT ((0)),
[wContactStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eAgentContact_wContactStatus] DEFAULT ('O')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eAgentContact] ADD CONSTRAINT [PK_eAgentContact] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
