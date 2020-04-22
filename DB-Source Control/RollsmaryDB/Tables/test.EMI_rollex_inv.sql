CREATE TABLE [test].[EMI_rollex_inv]
(
[inv_no] [varchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[inv_date] [varchar] (8) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[inv_period] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[value] [decimal] (12, 2) NULL,
[emp_id] [varchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ref_inv_no] [varchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[void_flag] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[void_date] [varchar] (8) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[void_time] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[void_user_id] [varchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[settle_flag] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[settle_date] [varchar] (8) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[settle_time] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[settle_user_id] [varchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[desc] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[create_date] [varchar] (8) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[create_time] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[modify_date] [varchar] (8) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[modify_time] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[create_user_id] [varchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[modify_user_id] [varchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[status] [char] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
