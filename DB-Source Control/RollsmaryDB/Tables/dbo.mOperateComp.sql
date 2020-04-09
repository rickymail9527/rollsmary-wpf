CREATE TABLE [dbo].[mOperateComp]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mOperateC__wCNam__4A6F98DB] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mOperateC__wStat__4B63BD14] DEFAULT ('A'),
[wCreateDateTime] [datetime2] NOT NULL CONSTRAINT [DF__mOperateC__wCrea__4C57E14D] DEFAULT ([dbo].[fnUTC8Now]()),
[wRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTerminatedDateTime] [datetime2] NULL,
[wMain] [bit] NOT NULL CONSTRAINT [DF__mOperateC__wMain__4D4C0586] DEFAULT ((0)),
[wCompGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCompGrpMain] [bit] NULL CONSTRAINT [DF__mOperateC__wComp__4E4029BF] DEFAULT ((0)),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mOperateC__wUpdD__4F344DF8] DEFAULT ([dbo].[fnUTC8Now]()),
[wCommRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mOperateC__wComm__50287231] DEFAULT ((0)),
[wAppBidTakeRest] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mOperateC__wAppB__511C966A] DEFAULT ('Y'),
[wIsOutside] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mOperateC__wIsOu__5210BAA3] DEFAULT ('N'),
[wCredit] [numeric] (18, 4) NULL,
[wCompGroup] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mOperateC__wComp__5304DEDC] DEFAULT (''),
[wIsCheckCredit] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mOperateC__wIsCh__53F90315] DEFAULT ('N'),
[wIsCheckCreditAddCapital] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mOperateC__wIsCh__54ED274E] DEFAULT ('N'),
[wCreditHoldMultiple] [numeric] (4, 2) NULL,
[wIsMainComp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mOperateC__wIsMa__55E14B87] DEFAULT ('N')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mOperateComp] ADD CONSTRAINT [mOperateComp_pk] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
