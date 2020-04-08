CREATE TABLE [dbo].[ApproverActionLog]
(
[RowID] [bigint] NOT NULL IDENTITY(1, 1),
[ApproverRID] [bigint] NOT NULL,
[GroupType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UserID] [bigint] NOT NULL,
[RecStatus] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[UpdDt] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[ApproverType] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[ApproverActionLog] ADD CONSTRAINT [PK__Approver__FFEE74512C793356] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
