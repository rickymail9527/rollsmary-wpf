CREATE TABLE [dbo].[eAgentLock] (
    [RowID]           BIGINT         IDENTITY (1, 1) NOT NULL,
    [wCompNo]         INT            NOT NULL,
    [wCageCodeIn]     VARCHAR (14)   NOT NULL,
    [wCurDateTime]    DATETIME2 (7)  DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wAgentCodeIn]    VARCHAR (14)   NOT NULL,
    [wActionCode]     VARCHAR (80)   NULL,
    [wToken]          CHAR (36)      NOT NULL,
    [wExt]            INT            NOT NULL,
    [wFailCnt]        INT            DEFAULT ((0)) NOT NULL,
    [wStatus]         CHAR (1)       NOT NULL,
    [wReqLock]        BIT            NOT NULL,
    [wUpdBy]          BIGINT         NOT NULL,
    [wUpdDt]          DATETIME2 (7)  DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wHasIVR]         BIT            CONSTRAINT [DF__eAgentLoc__wHasI__7082952F] DEFAULT ((0)) NOT NULL,
    [wIVRInputPwd]    VARCHAR (64)   NULL,
    [wIVRAgentCodeIn] VARCHAR (14)   NULL,
    [wMacAddr]        VARCHAR (50)   NULL,
    [wExpireDateTime] DATETIME2 (7)  NULL,
    [wAuthID]         BIGINT         NULL,
    [wRemark]         NVARCHAR (100) NULL,
    [wMachineName]    VARCHAR (100)  CONSTRAINT [DF_eAgentLock_wMachineName] DEFAULT ('') NOT NULL,
    [wFinalAuthID]    BIGINT         NULL,
    PRIMARY KEY NONCLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);












GO



GO



GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'二次授權', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eAgentLock', @level2type = N'COLUMN', @level2name = N'wFinalAuthID';


GO
CREATE NONCLUSTERED INDEX [IdxNC_eAgentLock_03_wToken]
    ON [dbo].[eAgentLock]([wStatus] ASC) WITH (DATA_COMPRESSION = PAGE);


GO
CREATE NONCLUSTERED INDEX [IdxNC_eAgentLock_02_wAgentCodeIn]
    ON [dbo].[eAgentLock]([wAgentCodeIn] ASC) WITH (DATA_COMPRESSION = PAGE);


GO
CREATE CLUSTERED INDEX [IdxC_eAgentLock_01_wToken]
    ON [dbo].[eAgentLock]([wToken] ASC) WITH (DATA_COMPRESSION = PAGE);

