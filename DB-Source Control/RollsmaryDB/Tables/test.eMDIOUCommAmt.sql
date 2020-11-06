CREATE TABLE [test].[eMDIOUCommAmt]
(
[RowID] [bigint] NOT NULL,
[wFollowUsrRid] [bigint] NOT NULL,
[wRefRID] [bigint] NOT NULL,
[wRefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wOrgCommAmt] [numeric] (18, 4) NOT NULL,
[wYear] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMDIOUCommAmt_wYear] DEFAULT (''),
[wMonth] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMDIOUCommAmt_wMonth] DEFAULT (''),
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eMDIOUCommAmt_wAmount] DEFAULT ((0)),
[wAmountHKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eMDIOUCommAmt_wAmountHKD] DEFAULT ((0)),
[wTotSetAmt] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eMDIOUCommAmt_wTotSetAmt] DEFAULT ((0)),
[wTotSetAmtHKD] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eMDIOUCommAmt_wTotSetAmtHKD] DEFAULT ((0)),
[wIsCurMthIOU] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMDIOUCommAmt_wIsCurMthIOU] DEFAULT ('N'),
[wIsCurMthSettle] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_eMDIOUCommAmt_wIsCurMthSettle] DEFAULT ('N'),
[wLastSettleDate] [date] NULL,
[wType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMDIOUCommAmt_wType] DEFAULT (''),
[wTranType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMDIOUCommAmt_wTranType] DEFAULT (''),
[wOperateRefNo] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMDIOUCommAmt_wOperateRefNo] DEFAULT (''),
[wIsMiss] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eMDIOUCommAmt_wIsMiss] DEFAULT ('N')
) ON [OLTP_DFG]
GO
ALTER TABLE [test].[eMDIOUCommAmt] ADD CONSTRAINT [PK_eMDIOUCommAmt_bk] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
