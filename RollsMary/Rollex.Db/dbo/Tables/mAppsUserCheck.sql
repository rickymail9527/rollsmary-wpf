CREATE TABLE [dbo].[mAppsUserCheck] (
    [RowID]   INT          IDENTITY (1, 1) NOT NULL,
    [wUuid]   VARCHAR (50) NOT NULL,
    [wActive] CHAR (1)     CONSTRAINT [DF_mAppsUserCheck_wActive] DEFAULT ('Y') NOT NULL,
    CONSTRAINT [PK_mAppsUserCheck] PRIMARY KEY CLUSTERED ([RowID] ASC)
);

