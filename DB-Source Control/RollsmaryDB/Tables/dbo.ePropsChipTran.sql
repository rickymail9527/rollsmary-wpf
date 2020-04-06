CREATE TABLE [dbo].[ePropsChipTran]
(
[RowID] [bigint] NOT NULL,
[wCompNo] [int] NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wEPlayType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ePropsChipTran_wPlayType] DEFAULT (''),
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDate] [date] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wTranType] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ePropsChipTran_wTranType] DEFAULT (''),
[wChipCode] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurrCode] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wChipTranRid] [bigint] NOT NULL CONSTRAINT [DF_ePropsChipTran_wChipTranRid] DEFAULT ((0)),
[wRollTranRid] [bigint] NOT NULL CONSTRAINT [DF_ePropsChipTran_wRollTranRid] DEFAULT ((0)),
[wResponseStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_ePropsChipTran_wResponseStatus] DEFAULT ('I'),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[ePropsChipTran] ADD CONSTRAINT [PK_ePropsChipTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'遊戲類：TB=電投，EB=好E投', 'SCHEMA', N'dbo', 'TABLE', N'ePropsChipTran', 'COLUMN', N'wEPlayType'
GO
