CREATE TABLE [dbo].[mSMSManageTel] (
    [RowID]    BIGINT         IDENTITY (1, 1) NOT NULL,
    [wType]    VARCHAR (50)   NULL,
    [wGroup]   NVARCHAR (50)  NULL,
    [wTel]     VARCHAR (3000) NULL,
    [wOutput]  VARCHAR (10)   NULL,
    [wLineGrp] NVARCHAR (10)  NULL,
    CONSTRAINT [PK_mSMSManageTel] PRIMARY KEY CLUSTERED ([RowID] ASC)
);





