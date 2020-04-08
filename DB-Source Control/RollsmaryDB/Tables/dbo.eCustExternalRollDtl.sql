CREATE TABLE [dbo].[eCustExternalRollDtl]
(
[RowID] [bigint] NOT NULL,
[wCustExternalRollRid] [bigint] NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF_eCustExternalRollDtl_wCurDateTime] DEFAULT ([dbo].[fnUTC8Now]()),
[wType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAmount] [numeric] (18, 4) NOT NULL CONSTRAINT [DF_eCustExternalRollDtl_wAmount] DEFAULT ((0)),
[wSysStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wResponseStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wHoldRefNo] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eCustExternalRollDtl_wHoldRefNo] DEFAULT (''),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_eCustExternalRollDtl_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eCustExternalRollDtl] ADD CONSTRAINT [PK_eCustExternalRollDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
