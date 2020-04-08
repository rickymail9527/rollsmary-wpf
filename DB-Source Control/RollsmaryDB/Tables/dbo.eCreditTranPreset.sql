CREATE TABLE [dbo].[eCreditTranPreset]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCreditStartDate] [date] NOT NULL,
[wCreditEndDate] [date] NOT NULL,
[wCreditCapitalAmt] [numeric] (18, 4) NOT NULL,
[wURemark] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCreditCapitalAmt_Org] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCreditTranPreset_wCreditCapitalAmt_Org] DEFAULT ((0)),
[wURemark_Org] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCreditTranPreset_wURemark_Org] DEFAULT (''),
[wRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wAuthBy] [bigint] NOT NULL CONSTRAINT [DF_eCreditTranPreset_wAuthBy] DEFAULT ((0)),
[wCreditTranRefRID] [bigint] NULL,
[wCreditPresetEndRID] [bigint] NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eCreditTranPreset] ADD CONSTRAINT [PK_eCreditTranPreset] PRIMARY KEY NONCLUSTERED  ([RowID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE CLUSTERED INDEX [CI_CreditTranRefRID ] ON [dbo].[eCreditTranPreset] ([wCreditTranRefRID]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'P = Pending / A = Active / C = Cancel / D = Done', 'SCHEMA', N'dbo', 'TABLE', N'eCreditTranPreset', 'COLUMN', N'wStatus'
GO
