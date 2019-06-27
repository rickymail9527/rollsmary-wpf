CREATE TABLE [dbo].[mAgentAssistance] (
    [wAgentCodeIn]          VARCHAR (14)  NOT NULL,
    [wBdGroup]              NVARCHAR (50) NULL,
    [wPriResponseStaff]     NVARCHAR (50) NULL,
    [wPriResponseTel]       VARCHAR (150) NULL,
    [wSecResponseStaff]     NVARCHAR (50) NULL,
    [wSecResponseTel]       VARCHAR (150) NULL,
    [wMarketResponseStaff]  NVARCHAR (50) NULL,
    [wMarketResponseTel]    VARCHAR (150) NULL,
    [wOverseaResponseStaff] NVARCHAR (50) NULL,
    [wOverseaResponseTel]   VARCHAR (150) NULL,
    [wSenseResponseStaff]   NVARCHAR (50) NULL,
    [wSenseResponseTel]     VARCHAR (150) NULL,
    [wMainResponseStaff]    NVARCHAR (50) NULL,
    [wMainResponseTel]      VARCHAR (150) NULL,
    [wUpdBy]                INT           NOT NULL,
    [wUpdDt]                DATETIME2 (7) DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    CONSTRAINT [PK_mAgentAssistance] PRIMARY KEY CLUSTERED ([wAgentCodeIn] ASC)
);












GO
