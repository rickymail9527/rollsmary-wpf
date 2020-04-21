CREATE TABLE [dbo].[PitCapitalTypeMapping]
(
[AmtType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitCapitalTypeMapping_AmtType] DEFAULT (''),
[DisplayType] [nvarchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitCapitalTypeMapping_DisplayType] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[PitCapitalTypeMapping] ADD CONSTRAINT [PK_PitCapitalTypeMapping] PRIMARY KEY CLUSTERED  ([AmtType]) ON [OLTP_DFG]
GO
