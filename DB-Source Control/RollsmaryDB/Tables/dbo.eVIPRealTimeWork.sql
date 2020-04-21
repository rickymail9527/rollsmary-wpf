CREATE TABLE [dbo].[eVIPRealTimeWork]
(
[RowID] [bigint] NOT NULL,
[wLatitude] [numeric] (11, 6) NOT NULL,
[wLongitude] [numeric] (11, 6) NOT NULL,
[wPublicIP] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCurDateTime] [datetime2] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wIsAPI] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUsrRid] [bigint] NOT NULL CONSTRAINT [DF_eVIPRealTimeWork_wUsrId] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eVIPRealTimeWork] ADD CONSTRAINT [PK_eVIPRealTimeWork] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
