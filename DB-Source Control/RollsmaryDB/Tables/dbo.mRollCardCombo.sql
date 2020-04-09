CREATE TABLE [dbo].[mRollCardCombo]
(
[RowId] [bigint] NOT NULL IDENTITY(1, 1),
[wCardCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mRollCardCombo] ADD CONSTRAINT [PK_mRollCardCombo_1] PRIMARY KEY CLUSTERED  ([RowId]) ON [OLTP_DFG]
GO
