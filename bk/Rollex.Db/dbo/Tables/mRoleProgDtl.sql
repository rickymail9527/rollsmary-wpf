CREATE TABLE [dbo].[mRoleProgDtl] (
    [RowID]   BIGINT          IDENTITY (1, 1) NOT NULL,
    [wRoleCd] VARCHAR (15)    NOT NULL,
    [wProgCd] VARCHAR (15)    NOT NULL,
    [wType]   VARCHAR (20)    NOT NULL,
    [wValue]  NVARCHAR (2000) NULL,
    [wUpdBy]  BIGINT          NULL,
    [wUpdDt]  DATETIME2 (7)   NULL,
    CONSTRAINT [PK_mRoleProgDtl] PRIMARY KEY CLUSTERED ([RowID] ASC)
);



