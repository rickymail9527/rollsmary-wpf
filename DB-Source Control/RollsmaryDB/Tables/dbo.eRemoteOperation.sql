CREATE TABLE [dbo].[eRemoteOperation]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[wRequestID] [bigint] NOT NULL,
[wType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wCompNo] [int] NOT NULL,
[wData] [nvarchar] (2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wRequestUpdBy] [bigint] NULL,
[wRequestDt] [datetime2] NOT NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [DF__eRemoteOp__wUpdD__7C7A5F0D] DEFAULT ([dbo].[fnUTC8Now]()),
[wRefRID] [bigint] NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eRemoteOperation] ADD CONSTRAINT [PK_eRemoteOperation] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eRemoteOperation01] ON [dbo].[eRemoteOperation] ([wCompNo], [wStatus], [wType]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eRemoteOperation02] ON [dbo].[eRemoteOperation] ([wStatus]) INCLUDE ([wCompNo], [wType]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
