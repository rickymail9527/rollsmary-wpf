CREATE TABLE [dbo].[mDepartment]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mDepartme__wCode__44985AA2] DEFAULT (''),
[wCName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mDepartme__wCNam__458C7EDB] DEFAULT (''),
[wEName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mDepartme__wENam__4680A314] DEFAULT (''),
[wDescr] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mDepartme__wDesc__4774C74D] DEFAULT (''),
[wCreateDate] [datetime2] NOT NULL,
[wActive] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mDepartment__wActive__550235E7] DEFAULT ('Y'),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mDepartme__wUpdD__495D0FBF] DEFAULT ([dbo].[fnUTC8Now]()),
[wUserLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mDepartme__wUser__4A5133F8] DEFAULT (''),
[wSeqNo] [smallint] NOT NULL CONSTRAINT [DF__mDepartment__wSeqNo__540E11AE] DEFAULT ((0)),
[wIsRealDept] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mDepartment_wIsRealDept] DEFAULT ('Y'),
[wIsForAgentRemark] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mDepartment_wIsForAgentRemark] DEFAULT ('Y'),
[wDeptCode_CRM] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mDepartme__wDept__3485E71D] DEFAULT (''),
[wDeptCode_Display] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mDepartme__wDept__5580BF47] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[mDepartment] ADD CONSTRAINT [PK_mDepartment_1] PRIMARY KEY CLUSTERED  ([wCode], [wUserLineGrp]) ON [PRIMARY]
GO
