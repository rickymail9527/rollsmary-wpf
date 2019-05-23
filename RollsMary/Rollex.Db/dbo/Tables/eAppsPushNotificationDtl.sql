CREATE TABLE [dbo].[eAppsPushNotificationDtl] (
    [RowID]           BIGINT          IDENTITY (1, 1) NOT NULL,
    [wAppsID]         NVARCHAR (30)   NOT NULL,
    [wDate]           DATE            NOT NULL,
    [wCurDateTime]    DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wAgentCodeIn]    VARCHAR (14)    NULL,
    [wRegistrationID] NVARCHAR (500)  NOT NULL,
    [wType]           VARCHAR (50)    NOT NULL,
    [wMessage]        NVARCHAR (2000) NULL,
    [wPushData]       NVARCHAR (2000) NOT NULL,
    [wStatus]         CHAR (2)        NULL,
    CONSTRAINT [PK_eAppsPushNotificationDtl] PRIMARY KEY CLUSTERED ([RowID] ASC)
);
















GO
