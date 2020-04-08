CREATE TABLE [dbo].[Questionnaire]
(
[QuestionCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[QuestionVersion] [int] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_Questionnaire_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[QuestionNo] [int] NOT NULL,
[SeqNo] [int] NOT NULL,
[IsMultiple] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Questionnaire_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_Questionnaire_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_Questionnaire_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[Questionnaire] ADD CONSTRAINT [PK_Questionnaire] PRIMARY KEY CLUSTERED  ([QuestionCode], [QuestionVersion]) ON [OLTP_DFG]
GO
