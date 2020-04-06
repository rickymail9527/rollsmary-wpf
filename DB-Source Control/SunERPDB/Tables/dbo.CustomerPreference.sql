CREATE TABLE [dbo].[CustomerPreference]
(
[RowID] [bigint] NOT NULL CONSTRAINT [DF_CustomerPreference_RowID] DEFAULT ((0)),
[CustomerRID] [bigint] NOT NULL CONSTRAINT [DF_CustomerPreference_CustomerRID] DEFAULT ((0)),
[PreferenceCode] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustomerPreference_PreferenceCode] DEFAULT ((0)),
[PreferenceValue] [nvarchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustomerPreference_Value] DEFAULT (''),
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF_CustomerPreference_Status] DEFAULT (''),
[CrtBy] [bigint] NOT NULL CONSTRAINT [DF_CustomerPreference_CrtBy] DEFAULT ((0)),
[CrtDT] [datetime2] NOT NULL CONSTRAINT [DF_CustomerPreference_CrtDT] DEFAULT ([dbo].[fnUTC8Now]()),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF_CustomerPreference_UpdBy] DEFAULT ((0)),
[UpdDT] [datetime2] NOT NULL CONSTRAINT [DF_CustomerPreference_UpdDT] DEFAULT ([dbo].[fnUTC8Now]())
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[CustomerPreference] ADD CONSTRAINT [PK_CustomerPreference] PRIMARY KEY CLUSTERED  ([RowID], [CustomerRID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [CustomerPreference_idx01] ON [dbo].[CustomerPreference] ([CustomerRID], [PreferenceCode]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'A / T', 'SCHEMA', N'dbo', 'TABLE', N'CustomerPreference', 'COLUMN', N'RecStatus'
GO
