CREATE TABLE [dbo].[mSpecialSMSSet]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wTemplateType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mSpecialS__wTemp__7C7E57C0] DEFAULT (''),
[wSMSType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mSpecialS__wSMST__7D727BF9] DEFAULT (''),
[wSMSGrp] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mSpecialS__wSMSG__7E66A032] DEFAULT (''),
[wUserType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mSpecialS__wUser__7F5AC46B] DEFAULT (''),
[wSpName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mSpecialS__wSpNa__004EE8A4] DEFAULT (''),
[wSpParam] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mSpecialS__wSpPa__01430CDD] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mSpecialS__wStat__02373116] DEFAULT ('A'),
[wSeq] [int] NOT NULL CONSTRAINT [DF__mSpecialSM__wSeq__032B554F] DEFAULT ((0)),
[wDesc] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mSpecialS__wDesc__041F7988] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mSpecialSMSSet] ADD CONSTRAINT [PK__mSpecialSMSSet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
