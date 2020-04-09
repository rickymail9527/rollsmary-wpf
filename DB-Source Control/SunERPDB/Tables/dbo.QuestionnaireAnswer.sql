CREATE TABLE [dbo].[QuestionnaireAnswer]
(
[QuestionCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_Table_1_RowID] DEFAULT ((0)),
[QuestionVersion] [int] NOT NULL,
[AnswerCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_QuestionnaireAnswer_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[SeqNo] [int] NOT NULL,
[IsOthers] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[OthersTitleCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_QuestionnaireAnswer_RecStatus] DEFAULT ('A')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[QuestionnaireAnswer] ADD CONSTRAINT [PK_QuestionnaireAnswer] PRIMARY KEY CLUSTERED  ([QuestionCode], [QuestionVersion], [AnswerCode]) ON [OLTP_DFG]
GO
