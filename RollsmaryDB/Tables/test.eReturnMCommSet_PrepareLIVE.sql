CREATE TABLE [test].[eReturnMCommSet_PrepareLIVE]
(
[Team] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Sales] [numeric] (18, 4) NULL,
[Leader] [numeric] (18, 4) NOT NULL,
[Manager] [numeric] (18, 4) NULL
) ON [OLTP_DFG]
GO
