CREATE TABLE [test].[MthInterest_ManualSMS]
(
[OrgRowID] [bigint] NOT NULL,
[NewRowID] [bigint] NOT NULL
) ON [OLTP_DFG]
GO
ALTER TABLE [test].[MthInterest_ManualSMS] ADD CONSTRAINT [PK_MthInterest_ManualSMS] PRIMARY KEY CLUSTERED  ([OrgRowID], [NewRowID]) ON [OLTP_DFG]
GO
