CREATE TABLE [dbo].[mDepartment]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mDepartme__wCode__00F75D6C] DEFAULT (''),
[wCName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mDepartme__wCNam__01EB81A5] DEFAULT (''),
[wEName] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mDepartme__wENam__02DFA5DE] DEFAULT (''),
[wDescr] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mDepartme__wDesc__03D3CA17] DEFAULT (''),
[wCreateDate] [datetime2] NOT NULL,
[wActive] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mDepartme__wActi__04C7EE50] DEFAULT ('Y'),
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__mDepartme__wUpdD__05BC1289] DEFAULT ([dbo].[fnUTC8Now]()),
[wUserLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mDepartme__wUser__06B036C2] DEFAULT (''),
[wSeqNo] [smallint] NOT NULL CONSTRAINT [DF__mDepartme__wSeqN__07A45AFB] DEFAULT ((0)),
[wIsRealDept] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mDepartment_wIsRealDept] DEFAULT ('Y'),
[wIsForAgentRemark] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_mDepartment_wIsForAgentRemark] DEFAULT ('Y'),
[wDeptCode_CRM] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mDepartme__wDept__31A7E3C4] DEFAULT (''),
[wDeptCode_Display] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__mDepartme__wDept__5580BF47] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mDepartment] ADD CONSTRAINT [PK_mDepartment_1] PRIMARY KEY CLUSTERED  ([wCode], [wUserLineGrp]) ON [OLTP_DFG]
GO
