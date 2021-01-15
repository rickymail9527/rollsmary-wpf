CREATE TABLE [dbo].[GiftApprovalImportTran]
(
[RowID] [bigint] NOT NULL,
[UploadRecordCnt] [int] NOT NULL,
[RecStatus] [char] (1) NOT NULL,
[CrtTimestamp] [datetime2] NOT NULL,
[UpdDT] [datetime2] NOT NULL,
[UpdBy] [bigint] NOT NULL,
[CrtBy] [bigint] NOT NULL
)
GO
ALTER TABLE [dbo].[GiftApprovalImportTran] ADD CONSTRAINT [PK_GiftApprovalImportTran] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
