CREATE TABLE [dbo].[eDeptReqRoomLog]
(
[RowID] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRemark] [nvarchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wRemarkDt] [datetime2] NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCrtBy] [bigint] NULL,
[wCrtDt] [datetime2] NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eDeptReqRoomLog] ADD CONSTRAINT [PK__eDeptReq__FFEE74515C93457C] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [IX_AgentCodeIn] ON [dbo].[eDeptReqRoomLog] ([wAgentCodeIn]) ON [CRM_DATA]
GO
