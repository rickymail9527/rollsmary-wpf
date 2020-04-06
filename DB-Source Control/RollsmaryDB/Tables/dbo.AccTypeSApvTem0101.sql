CREATE TABLE [dbo].[AccTypeSApvTem0101]
(
[編號] [float] NULL,
[戶口] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[戶主] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[會籍層級] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[近兩個月累積轉碼] [float] NULL,
[上下線] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[上線戶] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[上線組別] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[上線助理] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[是否特批尊悅_星級體驗] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[特批有期限至] [datetime] NULL
) ON [OLTP_DFG]
GO
