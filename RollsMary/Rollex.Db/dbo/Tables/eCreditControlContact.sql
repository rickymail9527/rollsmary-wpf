CREATE TABLE [dbo].[eCreditControlContact] (
    [RowID]              BIGINT          NOT NULL,
    [wSeq]               VARCHAR (26)    CONSTRAINT [DF_eCreditControlContact_wSeq] DEFAULT ((0)) NOT NULL,
    [wCompNo]            INT             NOT NULL,
    [wCageCodeIn]        VARCHAR (14)    NOT NULL,
    [wCurDateTime]       DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wDate]              DATE            NOT NULL,
    [wShift]             CHAR (1)        NOT NULL,
    [wPeriodCodeIn]      VARCHAR (14)    NULL,
    [wAgentCodeIn]       VARCHAR (14)    NOT NULL,
    [wContactPersonRID]  BIGINT          NOT NULL,
    [wRefNo]             VARCHAR (15)    DEFAULT ('') NOT NULL,
    [wType]              VARCHAR (10)    NOT NULL,
    [wCallNo]            VARCHAR (20)    NULL,
    [wLocation]          NVARCHAR (50)   NULL,
    [wContactDate]       DATE            NOT NULL,
    [wIOURefNo]          VARCHAR (8000)  NOT NULL,
    [wResponse]          NVARCHAR (1000) DEFAULT ('') NULL,
    [wSolution]          NVARCHAR (1000) DEFAULT ('') NULL,
    [wRemark]            NVARCHAR (1000) DEFAULT ('') NULL,
    [wFollowDateTime]    DATETIME2 (7)   NULL,
    [wAppointmentDate]   DATE            NULL,
    [wSolutionExpDate]   DATE            NULL,
    [wStatus]            CHAR (1)        DEFAULT ('A') NOT NULL,
    [wIOUOutstanding]    NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wIOUOutstandingF]   NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wIOUOutstandingY]   NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wIOUOverdue]        NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wPenalty]           NUMERIC (18, 4) DEFAULT ((0)) NOT NULL,
    [wUpdBy]             BIGINT          NOT NULL,
    [wUpdDt]             DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wAppointmentStatus] VARCHAR (10)    DEFAULT ('NONE') NOT NULL,
    [wSolutionExtDay]    INT             DEFAULT ((0)) NOT NULL,
    [wResponseStatus]    VARCHAR (15)    CONSTRAINT [DF__eCreditCo__wResp__531B8423] DEFAULT ('') NOT NULL,
    [wExpContactDate]    DATE            NULL,
    [wCannotContactDate] DATE            NULL,
    [wAppointmentDay]    INT             CONSTRAINT [DF__eCreditCo__wAppo__52275FEA] DEFAULT ((0)) NOT NULL,
    [wIsNotice]          CHAR (1)        CONSTRAINT [DF_eCreditControlContact_wIsNotice] DEFAULT ('0') NOT NULL,
    [wIsSolution]        CHAR (1)        CONSTRAINT [DF_eCreditControlContact_wIsSolution] DEFAULT ('0') NOT NULL,
    [wIsFailSolution]    CHAR (1)        CONSTRAINT [DF_eCreditControlContact_wIsFailSolution] DEFAULT ('0') NOT NULL,
    [wIsCreditContract]  CHAR (1)        CONSTRAINT [DF_eCreditControlContact_wIsCreditContract] DEFAULT ('0') NOT NULL,
    [wIsCashCheckNotice] CHAR (1)        CONSTRAINT [DF_eCreditControlContact_wIsCashCheckNotice] DEFAULT ('0') NOT NULL,
    [wIsCheckNotice]     CHAR (1)        CONSTRAINT [DF_eCreditControlContact_wIsCheckNotice] DEFAULT ('0') NOT NULL,
    [wIsPromissoryNote]  CHAR (1)        CONSTRAINT [DF_eCreditControlContact_wIsPromissoryNote] DEFAULT ('0') NOT NULL,
    [wIsCheck]           CHAR (1)        CONSTRAINT [DF_eCreditControlContact_wIsCheck] DEFAULT ('0') NOT NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC)
);









































GO



GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'MEETING/PHONE/DATE', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCreditControlContact', @level2type = N'COLUMN', @level2name = N'wType';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'A/T', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCreditControlContact', @level2type = N'COLUMN', @level2name = N'wStatus';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'延期天數', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCreditControlContact', @level2type = N'COLUMN', @level2name = N'wSolutionExtDay';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'NONE 未安排
SUGGEST 建議
INPROGRESS 安排中
FAIL 失敗
SUCCESS 已安排', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCreditControlContact', @level2type = N'COLUMN', @level2name = N'wAppointmentStatus';


GO
CREATE NONCLUSTERED INDEX [PI_eCreditControlContact01]
    ON [dbo].[eCreditControlContact]([wStatus] ASC, [wAgentCodeIn] ASC);

