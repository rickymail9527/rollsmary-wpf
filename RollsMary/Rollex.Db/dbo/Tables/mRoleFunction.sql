CREATE TABLE [dbo].[mRoleFunction] (
    [wRoleRid]    BIGINT        DEFAULT ((0)) NOT NULL,
    [wCompNo]     INT           NOT NULL,
    [wCageCodeIn] VARCHAR (14)  NOT NULL,
    [wRoleCd]     VARCHAR (15)  NOT NULL,
    [wFunctionCd] VARCHAR (40)  NOT NULL,
    [wActionType] VARCHAR (15)  NOT NULL,
    [wStatus]     CHAR (1)      DEFAULT ('T') NOT NULL,
    [wCrtBy]      BIGINT        NULL,
    [wCrtDt]      DATETIME2 (7) DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wUpdBy]      BIGINT        NULL,
    [wUpdDt]      DATETIME2 (7) DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    CONSTRAINT [PK_mRoleFunction] PRIMARY KEY CLUSTERED ([wRoleRid] ASC, [wFunctionCd] ASC, [wActionType] ASC)
);










GO
CREATE NONCLUSTERED INDEX [PI_mRoleFunction01]
    ON [dbo].[mRoleFunction]([wFunctionCd] ASC, [wActionType] ASC)
    INCLUDE([wRoleRid], [wStatus]);

