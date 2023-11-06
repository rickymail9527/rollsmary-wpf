CREATE TABLE [dbo].[eMDCommTran]
(
[RowID] [bigint] NOT NULL,
[wYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUsrRID] [bigint] NOT NULL,
[wOrgCashCommAmt] [numeric] (18, 4) NOT NULL,
[wOrgIOUCommAmt] [numeric] (18, 4) NOT NULL,
[wMRateIOUCommAmt] [numeric] (18, 4) NOT NULL,
[wReturnIOUCommAmt] [numeric] (18, 4) NOT NULL,
[wFinalCashCommAmt] [numeric] (18, 4) NOT NULL,
[wFinalIOUCommAmt] [numeric] (18, 4) NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wFinalRoleCommAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eMDCommTran_wFinalRoleCommAmt] DEFAULT ((0)),
[wOrgCashRoleCommAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eMDCommTran_wOrgCashRoleCommAmt] DEFAULT ((0)),
[wOrgIOURoleCommAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eMDCommTran_wOrgIOURoleCommAmt] DEFAULT ((0)),
[wTeamRID] [bigint] NOT NULL CONSTRAINT [DF_eMDCommTran_wTeamRID] DEFAULT ((0)),
[wOp_OrgIOUCommAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eMDCommTran_wOp_OrgIOUCommAmt] DEFAULT ((0)),
[wOp_ReturnIOUCommAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eMDCommTran_wOp_ReturnIOUCommAmt] DEFAULT ((0)),
[wOp_FinalIOUCommAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eMDCommTran_wOp_FinalIOUCommAmt] DEFAULT ((0)),
[wOp_FinalRoleCommAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eMDCommTran_wOp_FinalRoleCommAmt] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eMDCommTran] ADD CONSTRAINT [PK_eMDCommTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
