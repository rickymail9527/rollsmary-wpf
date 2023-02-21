CREATE TABLE [dbo].[eChipTranDtlTelebet]
(
[RowID] [bigint] NOT NULL,
[wChipTranRid] [bigint] NOT NULL,
[wTelebetTranRid] [bigint] NOT NULL,
[wTelebetSessionID] [bigint] NOT NULL,
[wTelbTranVer] [int] NOT NULL CONSTRAINT [DF_eChipTranDtlTelebet_wTelbTranVer] DEFAULT ((0))
) ON [OLTP_DFG]
GO
ALTER TABLE [dbo].[eChipTranDtlTelebet] ADD CONSTRAINT [PK_eChipTranDtlTelebet] PRIMARY KEY CLUSTERED  ([RowID]) ON [OLTP_DFG]
GO
