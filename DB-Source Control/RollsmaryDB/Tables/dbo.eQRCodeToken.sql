CREATE TABLE [dbo].[eQRCodeToken]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCreatedDateTime] [datetime2] NOT NULL,
[wGuid] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_eQRCodeToken_wGuid] DEFAULT ((0)),
[wRequestId] [bigint] NOT NULL CONSTRAINT [DF_eQRCodeToken_wRequestId] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eQRCodeToken] ADD CONSTRAINT [PK_eQRCodeToken_1] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PI_eQRCodeToken_01] ON [dbo].[eQRCodeToken] ([wAgentCodeIn], [wCreatedDateTime]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eQRCodeToken_02] ON [dbo].[eQRCodeToken] ([wGuid], [wAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
