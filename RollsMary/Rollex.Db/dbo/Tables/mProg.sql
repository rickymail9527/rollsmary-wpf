CREATE TABLE [dbo].[mProg] (
    [wProgCd]    VARCHAR (30)   NOT NULL,
    [wParentCd]  VARCHAR (30)   NOT NULL,
    [wCTitle]    NVARCHAR (50)  NULL,
    [wETitle]    NVARCHAR (50)  NULL,
    [wPath]      NVARCHAR (255) NULL,
    [wAdd]       VARCHAR (2)    NOT NULL,
    [wUpd]       VARCHAR (2)    NOT NULL,
    [wDel]       VARCHAR (2)    NOT NULL,
    [wExp]       VARCHAR (2)    NOT NULL,
    [wPnt]       VARCHAR (2)    NOT NULL,
    [wInMenu]    VARCHAR (2)    NULL,
    [wInRoleDef] VARCHAR (2)    NULL,
    [wSort]      VARCHAR (10)   NULL,
    [wCrtBy]     BIGINT         NULL,
    [wCrtDt]     DATETIME2 (7)  NULL,
    [wUpdBy]     BIGINT         NULL,
    [wUpdDt]     DATETIME2 (7)  DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    CONSTRAINT [mProg_PK] PRIMARY KEY CLUSTERED ([wProgCd] ASC) WITH (DATA_COMPRESSION = PAGE)
);











