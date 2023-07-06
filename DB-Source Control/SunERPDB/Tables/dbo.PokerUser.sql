CREATE TABLE [dbo].[PokerUser]
(
[UsrRID] [bigint] NOT NULL,
[NickName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS MASKED WITH (FUNCTION = 'partial(1, "X", 0)') NOT NULL,
[PreferLang] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
)
GO
ALTER TABLE [dbo].[PokerUser] ADD CONSTRAINT [PK_PokerUser] PRIMARY KEY CLUSTERED ([UsrRID])
GO
