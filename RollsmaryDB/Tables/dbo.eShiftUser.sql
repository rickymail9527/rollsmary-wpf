CREATE TABLE [dbo].[eShiftUser]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wCompNo] [int] NOT NULL,
[wDeptCode] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLineGrp] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wDutyCompNo] [int] NOT NULL,
[wDutyCageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eShiftUser_wDutyCageCodeIn] DEFAULT (''),
[wDate] [date] NOT NULL,
[wShift] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUserRID] [bigint] NOT NULL,
[wStartDt] [datetime2] NULL,
[wEndDt] [datetime2] NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eShiftUse__wUpdD__45E18496] DEFAULT ([dbo].[fnUTC8Now]()),
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eShiftUser_wGuid] DEFAULT (''),
[wType] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wOperateLocationGrp] [bigint] NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eShiftUser] ADD CONSTRAINT [PK__eShiftUser] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
