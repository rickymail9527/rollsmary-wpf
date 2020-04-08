CREATE TABLE [dbo].[eTransferCentre]
(
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTransferCentre_wCageCodeIn] DEFAULT (''),
[wCounter] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTransferCentre_wCounter] DEFAULT ('1'),
[wShiftDate] [date] NOT NULL CONSTRAINT [DF__eTransfer__wShif__72A93E15] DEFAULT (getdate()),
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eTransfer__wShif__739D624E] DEFAULT ((0)),
[wUsrLineGrp] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NOT NULL,
[wAuthBy] [bigint] NULL,
[wUpdDt] [datetime2] (0) NOT NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRollBackGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRollBackUpdBy] [bigint] NULL,
[wRollBackAuthBy] [bigint] NULL,
[wRollBackUpdDt] [datetime2] (0) NULL,
[wRollBackRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wSMSRemark] [nvarchar] (1500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCanVoid] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eTransfer__wCanV__74918687] DEFAULT ('N'),
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTransferCentre_wType] DEFAULT ('')
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [dbo].[eTransferCentre] ADD CONSTRAINT [PK__eTransfe__E9433AAA3D76647B] PRIMARY KEY CLUSTERED  ([wGuid]) ON [PRIMARY]
GO
EXEC sp_addextendedproperty N'MS_Description', N'綜合產生記錄先會為Y,
如果月結B數等會為N,控制權交由其他TABLE', 'SCHEMA', N'dbo', 'TABLE', N'eTransferCentre', 'COLUMN', N'wCanVoid'
GO
