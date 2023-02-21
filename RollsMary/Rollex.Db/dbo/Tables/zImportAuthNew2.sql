CREATE TABLE [dbo].[zImportAuthNew2] (
    [wAgentCode_Old]   NVARCHAR (255) NULL,
    [wAgentCode]       NVARCHAR (255) NULL,
    [wAgentCodeIn]     NVARCHAR (255) NULL,
    [wAgentType]       NVARCHAR (255) NULL,
    [wAuthType]        NVARCHAR (255) NULL,
    [wAuthIdentity]    NVARCHAR (255) NULL,
    [wCName]           NVARCHAR (255) NULL,
    [wEName]           NVARCHAR (255) NULL,
    [wNationalityDesc] NVARCHAR (255) NULL,
    [wNationality]     NVARCHAR (255) NULL,
    [wProvinceDesc]    NVARCHAR (255) NULL,
    [wProvince]        NVARCHAR (255) NULL,
    [wCity]            NVARCHAR (255) NULL,
    [wBirthDate]       DATETIME       NULL,
    [wTel]             NVARCHAR (255) NULL,
    [wTeam]            NVARCHAR (255) NULL
)
WITH (DATA_COMPRESSION = PAGE);





