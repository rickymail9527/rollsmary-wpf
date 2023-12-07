CREATE TABLE [dbo].[eSpecifyDinner]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTheme] [nvarchar] (3000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eSpecifyDinner_wStatus] DEFAULT ('O'),
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF_eSpecifyDinner_wCurDateTime] DEFAULT ([dbo].[fnUTC8Now]()),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eSpecifyDinner] ADD CONSTRAINT [PK_eSpecifyDinner] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSpecifyDinner01] ON [dbo].[eSpecifyDinner] ([wAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eSpecifyDinner02] ON [dbo].[eSpecifyDinner] ([wCurDateTime]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
