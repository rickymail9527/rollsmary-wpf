CREATE TABLE [dbo].[AgentProfileCustCredit]
(
[RowID] [bigint] NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileCustCredit_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[LocationGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCustCredit_LocationGrp] DEFAULT (''),
[AgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCustCredit_AgentCodeIn] DEFAULT (''),
[CustomerRID] [bigint] NOT NULL CONSTRAINT [DF_AgentProfileCustCredit_CustomerRID] DEFAULT ((0)),
[OutstandingAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentProfileCustCredit_OutstandingAmount] DEFAULT ((0)),
[CustCreditAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_AgentProfileCustCredit_CustCreditAmount] DEFAULT ((0)),
[ExpiryDate] [datetime2] NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_AgentProfileCustCredit_RecStatus] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_AgentProfileCustCredit_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_AgentProfileCustCredit_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[AgentProfileCustCredit] ADD CONSTRAINT [PK_AgentProfileCustCredit] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
