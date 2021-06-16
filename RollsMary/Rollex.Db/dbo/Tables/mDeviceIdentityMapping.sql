CREATE TABLE [dbo].[mDeviceIdentityMapping] (
    [RowID]     BIGINT         NOT NULL,
    [wType]     VARCHAR (50)   NOT NULL,
    [wDeviceID] NVARCHAR (200) NOT NULL,
    [wIdentity] NVARCHAR (200) NOT NULL,
    [wUpdDt]    DATETIME2 (7)  NOT NULL,
    CONSTRAINT [PK_mDeviceIdentityMapping] PRIMARY KEY CLUSTERED ([RowID] ASC)
);

