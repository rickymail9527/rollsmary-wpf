CREATE TABLE [dbo].[Approver]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[GroupType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UserID] [bigint] NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdDt] [datetime2] NOT NULL CONSTRAINT [DF__Approver__UpdDT__43044C94] DEFAULT (getdate()),
[UpdBy] [bigint] NOT NULL CONSTRAINT [DF__Approver__UpdBy__43F870CD] DEFAULT ((0)),
[ApproverType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Approver__Approv__44EC9506] DEFAULT ('')
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[Approver] ADD CONSTRAINT [PK__Approver__FFEE7451E058CF2F] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
CREATE NONCLUSTERED INDEX [Approver_idx] ON [dbo].[Approver] ([GroupType], [UserID]) WITH (FILLFACTOR=100) ON [OLTP_IFG]
GO
