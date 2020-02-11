CREATE TABLE [dbo].[eContactTranUsr]
(
[RowID] [bigint] NOT NULL,
[wContactTranRid] [bigint] NOT NULL,
[wUsrRid] [bigint] NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wDeptCd] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eContactTranUsr] ADD CONSTRAINT [PK_eContactTranUsr] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
