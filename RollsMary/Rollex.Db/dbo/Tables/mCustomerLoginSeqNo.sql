CREATE TABLE [dbo].[mCustomerLoginSeqNo] (
    [wAgentCodeIn] VARCHAR (14) NOT NULL,
    [wSeqNo]       INT          NULL,
    [wCustomerRid] BIGINT       CONSTRAINT [DF_mCustomerLoginSeqNo_wCustomerRid] DEFAULT ((0)) NOT NULL,
    [wTelbAcctVer] INT          CONSTRAINT [DF_mCustomerLoginSeqNo_wTelbAcctVer] DEFAULT ((0)) NOT NULL,
    CONSTRAINT [PK_mCustomerLoginSeqNo_1] PRIMARY KEY CLUSTERED ([wAgentCodeIn] ASC, [wCustomerRid] ASC, [wTelbAcctVer] ASC) ON [PRIMARY]
);





