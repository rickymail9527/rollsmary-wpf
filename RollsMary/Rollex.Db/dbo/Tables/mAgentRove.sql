CREATE TABLE [dbo].[mAgentRove] (
    [RowID]              BIGINT         NOT NULL,
    [wCompNo]            INT            NOT NULL,
    [wCageCodeIn]        VARCHAR (14)   NOT NULL,
    [wAgentCodeIn]       VARCHAR (14)   NOT NULL,
    [wAgentCode]         NVARCHAR (20)  NOT NULL,
    [wAgentCode_Old]     NVARCHAR (20)  NULL,
    [wAgentCode_Display] NVARCHAR (30)  NULL,
    [wType]              VARCHAR (10)   NOT NULL,
    [wCFirstName]        NVARCHAR (10)  NULL,
    [wCLastName]         NVARCHAR (10)  NULL,
    [wEFirstName]        VARCHAR (20)   NULL,
    [wELastName]         VARCHAR (20)   NULL,
    [wSex]               CHAR (1)       NULL,
    [wBirthDate]         DATE           NULL,
    [wBirthPlace]        VARCHAR (3)    NULL,
    [wIDType]            VARCHAR (10)   NULL,
    [wIDTypeRemark]      NVARCHAR (30)  NULL,
    [wIDNo]              VARCHAR (30)   NULL,
    [wIDExpiryDate]      DATE           NULL,
    [wAddress]           NVARCHAR (200) NULL,
    [wTel]               VARCHAR (50)   NULL,
    [wOccupation]        VARCHAR (10)   NULL,
    [wOccupationRemark]  NVARCHAR (50)  NULL,
    [wProfessional]      NVARCHAR (30)  NULL,
    [wNationality]       VARCHAR (3)    NULL,
    [wCreateDate]        DATE           NOT NULL,
    [wStatus]            CHAR (1)       NOT NULL,
    [wUpdBy]             VARCHAR (14)   NOT NULL,
    [wUpdDt]             DATETIME2 (7)  DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wIDIssuedCountry]   VARCHAR (3)    NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC)
);












GO
