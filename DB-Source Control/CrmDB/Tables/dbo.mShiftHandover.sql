CREATE TABLE [dbo].[mShiftHandover]
(
[RowID] [bigint] NOT NULL,
[wShiftDt] [date] NOT NULL,
[wDepartment] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wShiftRid] [bigint] NOT NULL,
[wCounterRid] [bigint] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSeqNo] [int] NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[mShiftHandover] ADD CONSTRAINT [PK__mShiftHa__FFEE74512715BFFE] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
