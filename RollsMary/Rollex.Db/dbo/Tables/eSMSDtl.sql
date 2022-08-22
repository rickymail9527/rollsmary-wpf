CREATE TABLE [dbo].[eSMSDtl] (
    [RowID]           BIGINT         NOT NULL,
    [wRefRowID]       BIGINT         NOT NULL,
    [wAgentCodeIn]    VARCHAR (14)   NULL,
    [wTel]            VARCHAR (500)  CONSTRAINT [DF__eSMSDtl__wTel__3A84152C] DEFAULT ('') NOT NULL,
    [wSendDateTime]   DATETIME2 (7)  DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wStatus]         VARCHAR (2)    NULL,
    [wTranID]         VARCHAR (1000) NULL,
    [wReportDateTime] DATETIME2 (7)  NULL,
    [wDoneDateTime]   DATETIME2 (7)  NULL,
    [wLang]           VARCHAR (5)    CONSTRAINT [DF__eSMSDtl__wLang__5132705A] DEFAULT ('') NULL,
    [wSeqNo]          VARCHAR (20)   NULL,
    [wAppsID]         VARCHAR (50)   NULL,
    [wAppsStatus]     CHAR (1)       NULL,
    [wAppReadStatus]  CHAR (1)       NULL,
    [wSendSMS]        VARCHAR (1)    CONSTRAINT [DF__eSMSDtl__wSendSM__5DF90549] DEFAULT ('') NULL,
    [wSMSProvider]    VARCHAR (10)   NULL,
    CONSTRAINT [PK__eSMSDtl__171946B0] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




















GO



GO
CREATE NONCLUSTERED INDEX [PI_eSMSDtl01]
    ON [dbo].[eSMSDtl]([wRefRowID] ASC, [wTranID] ASC, [wSeqNo] ASC)
    INCLUDE([wStatus]);


GO
CREATE NONCLUSTERED INDEX [PI_eSMSDtl02]
    ON [dbo].[eSMSDtl]([wTel] ASC, [wSendDateTime] ASC);

