CREATE TABLE [test].[zKeep_UsrSMSTel_Correct]
(
[RowID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustomerRid] [bigint] NULL,
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUserLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDialCode] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTel] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSMSGrp] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wManageLvlAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSeq] [int] NOT NULL CONSTRAINT [DF_UsrSMSTel_wSeq] DEFAULT ((0)),
[wTelCombine_Org] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_UsrSMSTel_Correct_wTelCombine] DEFAULT (''),
[wDialCode_Correct] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_UsrSMSTel_Correct_wDialCode_Correct] DEFAULT (''),
[wTel_Correct] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_UsrSMSTel_Correct_wTel_Correct] DEFAULT (''),
[wTelCombine_Correct] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_UsrSMSTel_Correct_wTelCombine_Correct] DEFAULT (''),
[wStatus] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_UsrSMSTel_Correct_wStatus] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [test].[zKeep_UsrSMSTel_Correct] ADD CONSTRAINT [PK__UsrSMSTe__FFEE7451E3ABB677] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
