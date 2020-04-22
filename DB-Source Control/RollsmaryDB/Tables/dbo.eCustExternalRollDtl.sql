CREATE TABLE [dbo].[eCustExternalRollDtl]
(
[RowID] [bigint] NOT NULL,
[wCustExternalRollRid] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eCustExte__wCurD__1ACD095F] DEFAULT ([dbo].[fnUTC8Now]()),
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__eCustExte__wAmou__1BC12D98] DEFAULT ((0)),
[wSysStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wResponseStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wHoldRefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eCustExte__wHold__1CB551D1] DEFAULT (''),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eCustExte__wUpdD__1DA9760A] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eCustExternalRollDtl] ADD CONSTRAINT [PK_eCustExternalRollDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
