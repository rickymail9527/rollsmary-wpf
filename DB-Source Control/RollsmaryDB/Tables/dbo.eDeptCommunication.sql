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
[wCurDateTime] [datetime2] NOT NULL CONSTRAINT [DF__eDeptComm__wCurD__35A0FB2C] DEFAULT ([dbo].[fnUTC8Now]()),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eDeptComm__wUpdD__36951F65] DEFAULT ([dbo].[fnUTC8Now]()),
[wUpdBy] [bigint] NOT NULL,
[wCreateBy] [bigint] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eDeptCommunication] ADD CONSTRAINT [PK_eDeptCommuncation] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
