CREATE TABLE [dbo].[CreditGroup]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_CreditGroup_RowID] DEFAULT ((0)),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_CreditGroup_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditGroup_RecStatus] DEFAULT ('A'),
[GroupName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CreditGroup_GroupName] DEFAULT (''),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CreditGroup_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CreditGroup_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
)
GO
