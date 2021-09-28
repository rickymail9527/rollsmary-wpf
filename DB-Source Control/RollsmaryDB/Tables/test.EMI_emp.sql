CREATE TABLE [test].[EMI_emp]
(
[id] [varchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[code] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[name] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[id_no] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[gender] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[phone] [varchar] (64) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[email] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[desc] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[btm_card] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[deposit_balance] [decimal] (12, 2) NULL,
[interest_balance] [decimal] (12, 2) NULL,
[credit_balance] [decimal] (12, 2) NULL,
[monthly_credit] [decimal] (12, 2) NULL,
[create_date] [varchar] (8) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[create_time] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[modify_date] [varchar] (8) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[modify_time] [varchar] (6) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[create_user_id] [varchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[modify_user_id] [varchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[status] [char] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
