CREATE TABLE [dbo].[mOperateComp]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mOperateC__wCNam__58DE7F1A] DEFAULT (''),
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mOperateC__wStat__59D2A353] DEFAULT ('A'),
[wCreateDateTime] [datetime2] NOT NULL CONSTRAINT [DF__mOperateC__wCrea__5AC6C78C] DEFAULT ([dbo].[fnUTC8Now]()),
[wRemark] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wTerminatedDateTime] [datetime2] NULL,
[wMain] [bit] NOT NULL CONSTRAINT [DF__mOperateC__wMain__34D6F425] DEFAULT ((0)),
[wCompGrp] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCompGrpMain] [bit] NULL CONSTRAINT [DF__mOperateC__wComp__06703FA0] DEFAULT ((0)),
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mOperateC__wUpdD__2DA7A64D] DEFAULT ([dbo].[fnUTC8Now]()),
[wCommRate] [numeric] (18, 4) NOT NULL CONSTRAINT [DF__mOperateC__wComm__6F589B75] DEFAULT ((0)),
[wAppBidTakeRest] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mOperateC__wAppB__6A2A9D5B] DEFAULT ('Y'),
[wIsOutside] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mOperateC__wIsOu__3A30A61F] DEFAULT ('N'),
[wCredit] [numeric] (18, 4) NULL,
[wCompGroup] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mOperateC__wComp__067BF7EF] DEFAULT (''),
[wIsCheckCredit] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mOperateComp_wIsCheckCredit] DEFAULT ('N'),
[wIsCheckCreditAddCapital] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mOperateC__wIsCh__33607FA3] DEFAULT ('N'),
[wCreditHoldMultiple] [numeric] (4, 2) NULL,
[wIsMainComp] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__mOperateC__wIsMa__3454A3DC] DEFAULT ('N')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mOperateComp] ADD CONSTRAINT [mOperateComp_pk] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
