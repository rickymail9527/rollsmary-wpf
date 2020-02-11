CREATE TABLE [dbo].[MemberSessionExitTime]
(
[wUserID] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMemberSessionID] [bigint] NULL,
[wZoneCD] [nvarchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wMemberSessionOutDate] [time] (0) NULL
) ON [OLTP_DFG]
GO
