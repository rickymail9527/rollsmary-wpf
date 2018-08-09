CREATE TABLE [dbo].[eTripSMSTraceLog]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wTripRid] [bigint] NOT NULL,
[wTripDtlRid] [bigint] NULL,
[wInfoType] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wPriority] [int] NOT NULL,
[wIsNew] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wMsg] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wSMSRid] [bigint] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eTripSMSTraceLog] ADD CONSTRAINT [PK_eTripSMSTraceLog] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
