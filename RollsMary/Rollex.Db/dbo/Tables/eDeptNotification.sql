CREATE TABLE [dbo].[eDeptNotification] (
    [RowID]        BIGINT         NOT NULL,
    [wFunctionCd]  VARCHAR (50)   NOT NULL,
    [wCompNo]      INT            NOT NULL,
    [wToCompNo]    VARCHAR (100)  CONSTRAINT [DF_eDeptNotification_wFmCompNo] DEFAULT ('') NOT NULL,
    [wAgentCodeIn] VARCHAR (14)   NOT NULL,
    [wCageCodeIn]  VARCHAR (14)   CONSTRAINT [DF_eDeptNotification_wCageCodeIn] DEFAULT ('') NOT NULL,
    [wCounter]     VARCHAR (2)    CONSTRAINT [DF_eDeptNotification_wCounter] DEFAULT ((1)) NOT NULL,
    [wRefNo]       VARCHAR (50)   NOT NULL,
    [wRefRid]      BIGINT         NOT NULL,
    [wRefTable]    VARCHAR (50)   NOT NULL,
    [wFmDeptRid]   BIGINT         NOT NULL,
    [wToDeptRid]   BIGINT         NOT NULL,
    [wStatus]      CHAR (1)       CONSTRAINT [DF_eDeptNotification_wStatus] DEFAULT ('O') NOT NULL,
    [wData]        NVARCHAR (MAX) NOT NULL,
    [wCurDateTime] DATETIME2 (7)  CONSTRAINT [DF_eDeptNotification_wCurDateTime] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wUpdDt]       DATETIME2 (7)  CONSTRAINT [DF_eDeptNotification_wUpdDt] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wUpdBy]       BIGINT         NOT NULL,
    [wCreateBy]    BIGINT         NOT NULL,
    CONSTRAINT [PK_eDeptNotification] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
) TEXTIMAGE_ON [PRIMARY];








GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'From CompNo', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eDeptNotification', @level2type = N'COLUMN', @level2name = N'wCompNo';

