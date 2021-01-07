CREATE TABLE [dbo].[eApiAuthTran] (
    [RowID]             BIGINT        NOT NULL,
    [wType]             VARCHAR (20)  NOT NULL,
    [wProcessType]      VARCHAR (50)  CONSTRAINT [DF_eApiAuthTran_wProcessType] DEFAULT ('') NOT NULL,
    [wAgentCodeIn]      VARCHAR (14)  NOT NULL,
    [wAgentCodeIn_Auth] VARCHAR (14)  CONSTRAINT [DF_eApiAuthTran_wAgentCodeIn_Auth] DEFAULT ('') NOT NULL,
    [wCurDateTime]      DATETIME2 (7) NOT NULL,
    [wReferGuid]        VARCHAR (50)  NOT NULL,
    [wGuid]             VARCHAR (30)  CONSTRAINT [DF_eApiAuthTran_wGuid] DEFAULT ('') NOT NULL,
    [wOneTimePassword]  VARCHAR (10)  CONSTRAINT [DF_eApiAuthTran_wOneTimePassword] DEFAULT ('') NOT NULL,
    [wStatus]           VARCHAR (1)   NOT NULL,
    [wFailCnt]          INT           CONSTRAINT [DF_eApiAuthTran_wFailCnt] DEFAULT ((0)) NOT NULL,
    [wSysFailCnt]       INT           CONSTRAINT [DF_eApiAuthTran_wSysFailCnt] DEFAULT ((0)) NOT NULL,
    [wResetOTPCnt]      INT           CONSTRAINT [DF_eApiAuthTran_wOTPResetCnt] DEFAULT ((0)) NOT NULL,
    CONSTRAINT [PK_eApiAuthTran] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);










GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'C=Closed, O=Open, F=Fail', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eApiAuthTran', @level2type = N'COLUMN', @level2name = N'wStatus';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Reset One Time Password Counter', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eApiAuthTran', @level2type = N'COLUMN', @level2name = N'wResetOTPCnt';


GO
CREATE NONCLUSTERED INDEX [PI_eApiAuthTran01]
    ON [dbo].[eApiAuthTran]([wAgentCodeIn] ASC)
    ON [PRIMARY];

