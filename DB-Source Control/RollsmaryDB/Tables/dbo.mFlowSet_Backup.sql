CREATE TABLE [dbo].[mFlowSet_Backup]
(
[RowID] [int] NOT NULL,
[wFlowCd] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeq] [int] NOT NULL,
[wFunctionCd] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCheckField] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCheckValue] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wQuery] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDisplayModel] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wParamField] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wValueField] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCanNew] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mFlowSet___wCanN__767A9A50] DEFAULT ('N'),
[wParamInModel] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wParamInField] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wParamInDllName] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wQueryForNew] [varchar] (5000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wQueryForAlert] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wNextStep] [int] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mFlowSet_Backup] ADD CONSTRAINT [PK__mFlowSet__FFEE74519A965612] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
