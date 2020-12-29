CREATE TABLE [dbo].[eApiAuthTranDtl] (
    [RowID]          BIGINT         NOT NULL,
    [wRefRowID]      BIGINT         NOT NULL,
    [wProcessID]     VARCHAR (50)   NOT NULL,
    [wStartDateTime] DATETIME2 (7)  NOT NULL,
    [wQueryStr]      NVARCHAR (MAX) CONSTRAINT [DF_eApiAuthTranDtl_wQueryStr] DEFAULT ('') NOT NULL,
    CONSTRAINT [PK_[eApiAuthTranDtl] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
) TEXTIMAGE_ON [PRIMARY];








GO
CREATE NONCLUSTERED INDEX [idx_RefRowID_ProcessID]
    ON [dbo].[eApiAuthTranDtl]([wRefRowID] ASC, [wProcessID] ASC)
    ON [PRIMARY];


GO
CREATE NONCLUSTERED INDEX [idx_RefRowID]
    ON [dbo].[eApiAuthTranDtl]([wRefRowID] ASC)
    ON [PRIMARY];


GO
CREATE NONCLUSTERED INDEX [PI_eApiAuthTranDtl01]
    ON [dbo].[eApiAuthTranDtl]([wStartDateTime] ASC, [wProcessID] ASC)
    ON [PRIMARY];

