CREATE TABLE [dbo].[zResx]
(
[wCode] [varchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wChineseVal] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wEnglishVal] [varchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[zResx] ADD CONSTRAINT [PK__zResx__F87BF90587619CC6] PRIMARY KEY CLUSTERED  ([wCode]) ON [OLTP_DFG]
GO
