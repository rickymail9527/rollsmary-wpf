CREATE TABLE [dbo].[eTransferCentre]
(
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NULL,
[wUsrLineGrp] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wUpdBy] [bigint] NOT NULL,
[wAuthBy] [bigint] NULL,
[wUpdDt] [datetime2] (0) NOT NULL,
[wSMSRemark] [nvarchar] (1500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRollBackGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRollBackUpdBy] [bigint] NULL,
[wRollBackAuthBy] [bigint] NULL,
[wRollBackUpdDt] [datetime2] (0) NULL,
[wRollBackRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCanVoid] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eTransfer__wCanV__6272D64C] DEFAULT ('N'),
[wShiftDate] [date] NOT NULL CONSTRAINT [DF__eTransfer__wShif__72A93E15] DEFAULT (getdate()),
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__eTransfer__wShif__739D624E] DEFAULT ((0)),
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTransferCentre_wType] DEFAULT (''),
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTransferCentre_wCageCodeIn] DEFAULT (''),
[wCounter] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eTransferCentre_wCounter] DEFAULT ('1')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eTransferCentre] ADD CONSTRAINT [PK__eTransfe__E9433AAA33EC089E] PRIMARY KEY CLUSTERED  ([wGuid]) ON [OLTP_DFG]
GO
