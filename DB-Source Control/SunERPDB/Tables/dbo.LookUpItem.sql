CREATE TABLE [dbo].[LookUpItem]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[RecType] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_LookUpItem_RecType] DEFAULT (''),
[RecCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__LookUp__RecCode__5D56B96F] DEFAULT (''),
[SeqNo] [smallint] NOT NULL CONSTRAINT [DF__LookUp__wSeqNo__540E11AE] DEFAULT ((0)),
[Title] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_LookUpItem_Title] DEFAULT (''),
[RecDesc] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_LookUpItem_RecDesc] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__LookUp__wActive__550235E7] DEFAULT ('A'),
[UpdBy] [bigint] NOT NULL,
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF__LookUp__UpdDT__6033261A] DEFAULT ([dbo].[fnUTC8Now]()),
[UserLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__LookUp__UserLine__61274A53] DEFAULT ('GLOBAL'),
[ParentCode] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_LookUpItem_ParentCode] DEFAULT (''),
[CanEdit] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__LookUp__CanEdit__621B6E8C] DEFAULT ('N'),
[CanSelect] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__LookUp__CanSelec__630F92C5] DEFAULT ('Y')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[LookUpItem] ADD CONSTRAINT [PK_LookUp] PRIMARY KEY CLUSTERED  ([RecType], [RecCode], [RecStatus], [UserLineGrp]) ON [OLTP_DFG]
GO
