CREATE TABLE [dbo].[eContactTranParticipant]
(
[RowID] [bigint] NOT NULL,
[wContactTranRid] [bigint] NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wParticipated] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCrtDt] [datetime2] NOT NULL,
[wCrtBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eContactTranParticipant] ADD CONSTRAINT [PK_eContactTranParticipant] PRIMARY KEY CLUSTERED  ([RowID]) ON [CRM_DATA]
GO
CREATE NONCLUSTERED INDEX [PI_eContactTranParticipant_01] ON [dbo].[eContactTranParticipant] ([wAgentCodeIn]) ON [CRM_DATA]
GO
