CREATE TABLE [dbo].[eTelebetFundTran]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wActionType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wCustomerRid] [bigint] NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL,
[wTotSetAmt] [numeric] (18, 4) NOT NULL,
[wCompanyCode] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSessionID] [bigint] NULL,
[wTranNo] [bigint] NULL,
[wRemark] [nvarchar] (300) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdDt] [datetime2] NOT NULL,
[wTelbBPlayRatio] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eTelebetF__wTelb__4E36081E] DEFAULT ((0)),
[wRollingAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eTelebetFundTran_wTelbBPlayRatio1] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eTelebetFundTran] ADD CONSTRAINT [PK_eTelebetFundTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
