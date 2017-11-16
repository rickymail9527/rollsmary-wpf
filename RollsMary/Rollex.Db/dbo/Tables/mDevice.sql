CREATE TABLE [dbo].[mDevice] (
    [RowID]       BIGINT         IDENTITY (1, 1) NOT NULL,
    [wDeviceID]   VARCHAR (50)   NOT NULL,
    [wCompNo]     INT            NOT NULL,
    [wUsageType]  VARCHAR (50)   NULL,
    [wDeviceType] VARCHAR (50)   NULL,
    [wRemarks]    NVARCHAR (100) NULL,
    CONSTRAINT [PK_mDevice] PRIMARY KEY CLUSTERED ([RowID] ASC)
);

