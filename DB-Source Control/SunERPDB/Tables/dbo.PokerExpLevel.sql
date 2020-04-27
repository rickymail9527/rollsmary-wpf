CREATE TABLE [dbo].[PokerExpLevel]
(
[RecLevel] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[FromExp] [bigint] NOT NULL,
[ToExp] [bigint] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
