CREATE TABLE [dbo].[eDeptCommunication]
(
[RowID] [bigint] NOT NULL,
[wFunctionCd] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRefNo] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRefRid] [bigint] NOT NULL,
[wRefTable] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wFmDeptRid] [bigint] NOT NULL,
[wToDeptRid] [bigint] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wData] [nvarchar] (max) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF_eDeptCommuncation_wCurDateTime] DEFAULT ([dbo].[fnUTC8Now]()),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF_eDeptCommuncation_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()),
[wUpdBy] [bigint] NOT NULL,
[wCreateBy] [bigint] NOT NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [dbo].[eDeptCommunication] ADD CONSTRAINT [PK_eDeptCommuncation] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
