CREATE TABLE [dbo].[SunpplUserEnquiryLog]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[RefRowID] [bigint] NOT NULL,
[UsrRid] [bigint] NOT NULL,
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[OperateName] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[FunctionCode] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[FunctionCodeDisplay] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ActionType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[CurDateTime] [datetime2] NOT NULL CONSTRAINT [DF_SunpplUserEnquiryLog_CurDateTime] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
ALTER TABLE [dbo].[SunpplUserEnquiryLog] ADD CONSTRAINT [PK_SunpplUserEnquiryLog] PRIMARY KEY CLUSTERED ([RowID])
GO
