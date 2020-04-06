CREATE TABLE [dbo].[eVIPRealTimeWorkDtl]
(
[RowID] [bigint] NOT NULL,
[wVIPRealTimeWorkRid] [bigint] NOT NULL,
[wType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eVIPRealTimeWorkDtl_wType] DEFAULT (''),
[wWorkType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRemark] [nvarchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wLocationType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wLocationCompNo] [int] NOT NULL,
[wLocationName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wToLocationType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wToLocationCompNo] [int] NOT NULL,
[wToLocationName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRecordDatetime] [datetime2] NOT NULL CONSTRAINT [DF_eVIPRealTimeWorkDtl_wRecordDatetime] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eVIPRealTimeWorkDtl] ADD CONSTRAINT [PK_eVIPRealTimeWorkDtl] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eVIPRealTimeWorkDtl_01] ON [dbo].[eVIPRealTimeWorkDtl] ([wVIPRealTimeWorkRid]) INCLUDE ([RowID], [wAgentCodeIn], [wCompNo], [wLocationCompNo], [wLocationName], [wLocationType], [wRemark], [wToLocationCompNo], [wToLocationName], [wToLocationType], [wWorkType]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
