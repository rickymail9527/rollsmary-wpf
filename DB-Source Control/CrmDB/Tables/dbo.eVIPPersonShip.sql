CREATE TABLE [dbo].[eVIPPersonShip]
(
[wVIPPersonRid] [bigint] NOT NULL,
[wVIPPersonRefRid] [bigint] NOT NULL,
[wIsBirthday] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NOT NULL,
[wUpdDt] [datetime2] NOT NULL
) ON [CRM_DATA]
GO
ALTER TABLE [dbo].[eVIPPersonShip] ADD CONSTRAINT [PK__eVIPPers__7B4E0FD78DD52F08] PRIMARY KEY CLUSTERED  ([wVIPPersonRid], [wVIPPersonRefRid]) ON [CRM_DATA]
GO
