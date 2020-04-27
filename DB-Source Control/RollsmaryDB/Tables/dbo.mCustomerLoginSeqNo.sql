CREATE TABLE [dbo].[mCustomerLoginSeqNo]
(
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [int] NULL,
[wCustomerRid] [bigint] NOT NULL CONSTRAINT [DF_mCustomerLoginSeqNo_wCustomerRid] DEFAULT ((0)),
[wTelbAcctVer] [int] NOT NULL CONSTRAINT [DF_mCustomerLoginSeqNo_wTelbAcctVer] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mCustomerLoginSeqNo] ADD CONSTRAINT [PK_mCustomerLoginSeqNo_1] PRIMARY KEY CLUSTERED  ([wAgentCodeIn], [wCustomerRid], [wTelbAcctVer]) ON [OLTP_DFG]
GO
