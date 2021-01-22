CREATE TABLE [test].[eEasyDiffRollingDtl]
(
[wSessionID] [float] NULL,
[wZoneCD] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRoll_S] [float] NULL,
[wRoll_MI] [float] NULL,
[wRoll_C] [float] NULL,
[wRoll_I] [float] NULL,
[wRoll_CI] [float] NULL
) ON [OLTP_DFG]
GO
