CREATE TABLE [dbo].[eChipTranDtlTelebet] (
    [RowID]             BIGINT NOT NULL,
    [wChipTranRid]      BIGINT NOT NULL,
    [wTelebetTranRid]   BIGINT NOT NULL,
    [wTelebetSessionID] BIGINT NOT NULL,
    CONSTRAINT [PK_eChipTranDtlTelebet] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);

