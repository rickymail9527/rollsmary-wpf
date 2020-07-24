CREATE TABLE [SUNCITY-GROUP\kris.kou.acs].[krisinsert]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDate] [date] NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStartDateTime] [datetime2] NULL,
[wEndDateTime] [datetime2] NULL,
[wComplete] [tinyint] NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL,
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
