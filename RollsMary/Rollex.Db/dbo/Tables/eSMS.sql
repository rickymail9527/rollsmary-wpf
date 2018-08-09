CREATE TABLE [dbo].[eSMS] (
    [RowID]               BIGINT          NOT NULL,
    [wCompNo]             INT             NOT NULL,
    [wCageCodeIn]         VARCHAR (14)    CONSTRAINT [DF__eSMS__wCageCodeI__5B9BBB8B] DEFAULT ('1000000001') NULL,
    [wDate]               DATE            NOT NULL,
    [wCurDateTime]        DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wShift]              CHAR (10)       NOT NULL,
    [wSendGrp]            VARCHAR (1000)  NOT NULL,
    [wMessage]            NVARCHAR (4000) NOT NULL,
    [wSendDateTime]       DATETIME2 (7)   NULL,
    [wType]               VARCHAR (50)    NULL,
    [wLineGrp]            NVARCHAR (10)   NULL,
    [wStatus]             VARCHAR (2)     NULL,
    [wUpdBy]              BIGINT          NULL,
    [wUpdDt]              DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wRelatedAgentCodeIn] VARCHAR (1000)  NULL,
    [wRoomId]             SMALLINT        CONSTRAINT [DF__eSMS__wRoomId__5C8FDFC4] DEFAULT ((0)) NULL,
    [wIsSentUpLvl]        CHAR (1)        CONSTRAINT [DF_eSMS_wIsSentUpLvl] DEFAULT ('N') NULL,
    [wBatchNo]            VARCHAR (20)    NULL,
    [wAgentLevel]         INT             NULL,
    [wReferRid]           BIGINT          NULL,
    [wActionDt]           DATETIME2 (7)   NULL,
    [wSendType]           VARCHAR (10)    NULL,
    CONSTRAINT [PK__eSMS__FFEE74511AC9B2C3] PRIMARY KEY CLUSTERED ([RowID] ASC)
);






















GO



GO



GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Q: Queue, H: Hold', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eSMS', @level2type = N'COLUMN', @level2name = N'wStatus';


GO
CREATE NONCLUSTERED INDEX [PI_eSMS03_wCurDateTime]
    ON [dbo].[eSMS]([wCurDateTime] ASC)
    INCLUDE([RowID], [wLineGrp], [wSendGrp], [wType]);


GO
CREATE NONCLUSTERED INDEX [PI_eSMS01]
    ON [dbo].[eSMS]([wType] ASC, [wCurDateTime] ASC);


GO
