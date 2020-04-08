CREATE TABLE [dbo].[AgentAccountTypeTemp3]
(
[組別] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[戶口] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[戶主] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[下數] [float] NULL,
[由層級（舊）] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[至層級（新）] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[內部特批條件] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[上線戶口] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[組別1] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[助理] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[主管是否特批] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[特批至至層級（新）] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[備註] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
