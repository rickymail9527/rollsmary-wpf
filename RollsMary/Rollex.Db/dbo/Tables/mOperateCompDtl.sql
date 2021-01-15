CREATE TABLE [dbo].[mOperateCompDtl] (
    [RowID]               BIGINT          IDENTITY (1, 1) NOT NULL,
    [wOperateCompRID]     BIGINT          NOT NULL,
    [wCurDateTime]        DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wAgentCodeIn]        VARCHAR (14)    NULL,
    [wCName]              NVARCHAR (50)   CONSTRAINT [DF__tmp_ms_xx__wCNam__375E5B15] DEFAULT ('') NOT NULL,
    [wTelSMS]             VARCHAR (200)   NULL,
    [wRemark]             NVARCHAR (1000) NULL,
    [wShare]              NUMERIC (18, 4) NULL,
    [wStatus]             CHAR (1)        NOT NULL,
    [wTerminatedDatetime] DATETIME2 (7)   NULL,
    [wUpdBy]              BIGINT          NOT NULL,
    [wUpdDt]              DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wCreateDateTime]     DATETIME2 (7)   NULL,
    [wIsSMSShowAgent]     CHAR (1)        CONSTRAINT [DF_mOperateCompDtl_wIsSMSShowAgent] DEFAULT ('N') NULL,
    [wIsSMSShowAllRatio]  CHAR (1)        CONSTRAINT [DF_mOperateCompDtl_wIsSMSShowAllRatio] DEFAULT ('N') NULL,
    [wIsManagement]       CHAR (1)        CONSTRAINT [DF_mOperateCompDtl_wIsManagement] DEFAULT ('N') NULL,
    [wUseAppNotify]       CHAR (1)        CONSTRAINT [DF__mOperateC__wUseA__39BBA4D3] DEFAULT ('N') NOT NULL,
    [wSendSMS]            CHAR (1)        CONSTRAINT [DF__tmp_ms_xx__wSend__3C231032] DEFAULT ('Y') NOT NULL,
    CONSTRAINT [mOperateCompDtl_pk] PRIMARY KEY CLUSTERED ([RowID] ASC)
);
















GO
