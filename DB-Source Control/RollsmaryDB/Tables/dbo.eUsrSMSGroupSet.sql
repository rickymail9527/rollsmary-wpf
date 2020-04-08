CREATE TABLE [dbo].[eUsrSMSGroupSet]
(
[RowID] [bigint] NOT NULL,
[wSMSGrp] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wAgentCodeIn] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wCustomerRid] [bigint] NULL,
[wOutputType] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[wUpdBy] [bigint] NOT NULL CONSTRAINT [D_eUsrSMSGroupSet_wUpdBy] DEFAULT ((0)),
[wUpdDt] [datetime2] NOT NULL CONSTRAINT [D_eUsrSMSGroupSet_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]())
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[eUsrSMSGroupSet] ADD CONSTRAINT [PK__eUsrSMSG__FFEE745187DB7A44] PRIMARY KEY CLUSTERED  ([RowID]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [PI_eUsrSMSGroupSet01] ON [dbo].[eUsrSMSGroupSet] ([wAgentCodeIn]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eUsrSMSGroupSet02] ON [dbo].[eUsrSMSGroupSet] ([wCustomerRid]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
CREATE NONCLUSTERED INDEX [PI_eUsrSMSGroupSet03] ON [dbo].[eUsrSMSGroupSet] ([wOutputType]) INCLUDE ([wSMSGrp], [wStatus]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
EXEC sp_addextendedproperty N'MS_Description', N'SMS | UO | SC', 'SCHEMA', N'dbo', 'TABLE', N'eUsrSMSGroupSet', 'COLUMN', N'wOutputType'
GO
