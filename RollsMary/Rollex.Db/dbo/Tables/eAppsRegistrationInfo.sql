CREATE TABLE [dbo].[eAppsRegistrationInfo] (
    [RowID]           BIGINT        IDENTITY (1, 1) NOT NULL,
    [wAppsID]         VARCHAR (50)  NOT NULL,
    [wRegistrationID] VARCHAR (500) NOT NULL,
    [wAgentCodeIn]    VARCHAR (14)  NOT NULL,
    [wStatus]         CHAR (1)      DEFAULT ('A') NOT NULL,
    CONSTRAINT [PK_eAppsRegistrationInfo] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);














GO
