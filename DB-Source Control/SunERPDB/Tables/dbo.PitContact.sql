CREATE TABLE [dbo].[PitContact]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_PitContact_RowID] DEFAULT ((0)),
[CompNo] [int] NOT NULL CONSTRAINT [DF_PitContact_CompNo] DEFAULT ((0)),
[CageCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitContact_CageCodeIn] DEFAULT (''),
[PitTranRID] [bigint] NOT NULL CONSTRAINT [DF_PitContact_PitTranRID] DEFAULT ((0)),
[CrtTimestamp] [datetime2] NOT NULL CONSTRAINT [DF_PitContact_CrtTimestamp] DEFAULT ([dbo].[fnUTC8Now]()),
[PitAuthType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitContact_PitAuthType] DEFAULT (''),
[ReferRID] [bigint] NOT NULL CONSTRAINT [DF_PitContact_ReferRID] DEFAULT ((0)),
[CustName] [nvarchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitContact_CustName] DEFAULT (''),
[ContactDetail] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitContact_ContactDetail] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_PitContact_RecStatus] DEFAULT ('A'),
[CreateBy] [bigint] NOT NULL CONSTRAINT [DF_PitContact_CreateBy] DEFAULT ((0)),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_PitContact_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_PitContact_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[PitContact] ADD CONSTRAINT [PK_PitContact] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [PitContact_idx02] ON [dbo].[PitContact] ([CompNo], [CageCodeIn], [RecStatus]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PitContact_idx01] ON [dbo].[PitContact] ([PitTranRID], [RecStatus]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'A / T', 'SCHEMA', N'dbo', 'TABLE', N'PitContact', 'COLUMN', N'RecStatus'
GO
