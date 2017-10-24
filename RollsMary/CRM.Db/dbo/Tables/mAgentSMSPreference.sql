CREATE TABLE [dbo].[mAgentSMSPreference] (
    [wAgentCodeIn] VARCHAR (14)  NOT NULL,
    [wSmsType]     VARCHAR (50)  NOT NULL,
    [wIsIgnore]    CHAR (1)      CONSTRAINT [DF_mAgentSMSPreference_wIsIgnore] DEFAULT ('N') NOT NULL,
    [wUpdDt]       DATETIME2 (7) NOT NULL,
    [wUpdBy]       BIGINT        NOT NULL,
    CONSTRAINT [PK_mAgentSMSPreference] PRIMARY KEY CLUSTERED ([wAgentCodeIn] ASC, [wSmsType] ASC)
);

