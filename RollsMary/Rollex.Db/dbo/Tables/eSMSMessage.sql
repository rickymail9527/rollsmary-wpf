CREATE TABLE [dbo].[eSMSMessage] (
    [RowID]     BIGINT          NOT NULL,
    [wRefRowID] BIGINT          NOT NULL,
    [wLang]     VARCHAR (5)     DEFAULT ('') NULL,
    [wMessage]  NVARCHAR (4000) NOT NULL,
    CONSTRAINT [PK_eSMSMessage_1] PRIMARY KEY NONCLUSTERED ([RowID] ASC)
);














GO



GO
CREATE CLUSTERED INDEX [IdxC_eSMSMessage_01_wRefRowID]
    ON [dbo].[eSMSMessage]([wRefRowID] ASC, [wLang] ASC) WITH (DATA_COMPRESSION = PAGE);


GO
