CREATE TABLE [dbo].[PokerUser]
(
[UsrRID] [bigint] NOT NULL,
[NickName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[PreferLang] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[PokerUser] ADD CONSTRAINT [PK_PokerUser] PRIMARY KEY CLUSTERED  ([UsrRID]) ON [OLTP_DFG]
GO
