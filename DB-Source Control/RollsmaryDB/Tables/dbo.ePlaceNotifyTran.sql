CREATE TABLE [dbo].[ePlaceNotifyTran]
(
[RowID] [bigint] NOT NULL,
[wRollTranRID] [bigint] NOT NULL CONSTRAINT [DF__ePlaceNot__wRoll__68B5BF87] DEFAULT ((0)),
[wCompNo] [int] NOT NULL CONSTRAINT [DF__ePlaceNot__wComp__69A9E3C0] DEFAULT ((0)),
[wType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__ePlaceNot__wType__6A9E07F9] DEFAULT ('N'),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__ePlaceNot__wAgen__6B922C32] DEFAULT (''),
[wDescrption] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__ePlaceNot__wDesc__6C86506B] DEFAULT (''),
[wAmount] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__ePlaceNot__wAmou__6D7A74A4] DEFAULT ((0)),
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__ePlaceNot__wCurD__6E6E98DD] DEFAULT ([dbo].[fnUTC8Now]()),
[wCreateBy] [bigint] NOT NULL CONSTRAINT [DF__ePlaceNot__wCrea__6F62BD16] DEFAULT (''),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__ePlaceNot__wUpdD__7056E14F] DEFAULT ([dbo].[fnUTC8Now]()),
[wConfirmBy] [bigint] NULL,
[wConfirmDt] [datetime2] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[ePlaceNotifyTran] ADD CONSTRAINT [PK_ePlaceNotifyTran] PRIMARY KEY NONCLUSTERED  ([RowID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE CLUSTERED INDEX [CI_RollTranRID] ON [dbo].[ePlaceNotifyTran] ([wRollTranRID]) ON [OLTP_DFG]
GO
