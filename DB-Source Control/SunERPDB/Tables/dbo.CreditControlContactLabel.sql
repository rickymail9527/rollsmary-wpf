CREATE TABLE [dbo].[CreditControlContactLabel]
(
[ContactRID] [bigint] NOT NULL CONSTRAINT [DF_CreditControlContactLabel_ContactRID] DEFAULT ((0)),
[LabelCode] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditControlContactLabel_LabelCode] DEFAULT (''),
[LabelTotalCount] [int] NOT NULL CONSTRAINT [DF_CreditControlContactLabel_LabelTotalCount] DEFAULT ((0)),
[ContinuousCount] [int] NOT NULL CONSTRAINT [DF_CreditControlContactLabel_ContinuousCount] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[CreditControlContactLabel] ADD CONSTRAINT [PK__CreditCo__E59E63BC63F71040] PRIMARY KEY CLUSTERED  ([ContactRID], [LabelCode]) ON [OLTP_DFG]
GO
