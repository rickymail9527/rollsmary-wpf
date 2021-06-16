CREATE TABLE [test].[zKeep_mCustomer_OP19164]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCustomerRid] [bigint] NOT NULL,
[wCustCName] [nvarchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wGroup] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsTelbet] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wNewCustomerRid] [bigint] NULL,
[wNewIsTelbet] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wIsGenNew] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [OLTP_DFG]
GO
