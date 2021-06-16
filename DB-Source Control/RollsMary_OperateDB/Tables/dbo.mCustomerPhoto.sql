CREATE TABLE [dbo].[mCustomerPhoto]
(
[RowID] [bigint] NOT NULL,
[wRefRid] [bigint] NOT NULL,
[wPhoto] [varbinary] (max) NULL,
[wIDCopy] [varbinary] (max) NULL,
[wPassport] [varbinary] (max) NULL,
[wAppForm] [varbinary] (max) NULL,
[wUpdBy] [bigint] NULL,
[wUpdDt] [datetime2] NULL CONSTRAINT [DF__mCustomer__wUpdD__320C68B7] DEFAULT ([dbo].[fnUTC8Now]()),
[wPhotoDt] [datetime2] NULL,
[wIDCopyDt] [datetime2] NULL,
[wPassportDt] [datetime2] NULL,
[wAppFormDt] [datetime2] NULL,
[wImportRid] [bigint] NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[mCustomerPhoto] ADD CONSTRAINT [PK__mCustomerPhoto__3864608B] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
