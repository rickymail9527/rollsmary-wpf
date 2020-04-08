CREATE TABLE [dbo].[ePlaceNotifyTran]
(
[RowID] [bigint] NOT NULL,
[wRollTranRID] [bigint] NOT NULL CONSTRAINT [DF__ePlaceNot__wRoll__22CD5283] DEFAULT ((0)),
[wCompNo] [int] NOT NULL CONSTRAINT [DF__ePlaceNot__wComp__23C176BC] DEFAULT ((0)),
[wType] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__ePlaceNot__wType__24B59AF5] DEFAULT ('N'),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__ePlaceNot__wAgen__25A9BF2E] DEFAULT (''),
[wDescrption] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__ePlaceNot__wDesc__269DE367] DEFAULT (''),
[wAmount] [numeric] (22, 4) NOT NULL CONSTRAINT [DF__ePlaceNot__wAmou__279207A0] DEFAULT ((0)),
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__ePlaceNot__wCurD__28862BD9] DEFAULT ([dbo].[fnUTC8Now]()),
[wCreateBy] [bigint] NOT NULL CONSTRAINT [DF__ePlaceNot__wCrea__297A5012] DEFAULT (''),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__ePlaceNot__wCrea__2A6E744B] DEFAULT ([dbo].[fnUTC8Now]()),
[wConfirmBy] [bigint] NULL,
[wConfirmDt] [datetime2] NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[ePlaceNotifyTran] ADD CONSTRAINT [PK_ePlaceNotifyTran] PRIMARY KEY NONCLUSTERED  ([RowID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE CLUSTERED INDEX [CI_RollTranRID] ON [dbo].[ePlaceNotifyTran] ([wRollTranRID]) ON [PRIMARY]
GO
