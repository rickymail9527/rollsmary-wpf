CREATE TABLE [dbo].[eSuggestTran] (
    [RowID]        BIGINT         NOT NULL,
    [wCompNo]      INT            NOT NULL,
    [wCageCodeIn]  VARCHAR (14)   NOT NULL,
    [wLocation]    NVARCHAR (15)  NULL,
    [wCurDateTime] DATETIME2 (7)  DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wAgentCodeIn] VARCHAR (14)   NULL,
    [wRemark]      NVARCHAR (500) NULL,
    [wUpdBy]       BIGINT         NULL,
    [wUpdDt]       DATETIME2 (7)  DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wCustFeature] NVARCHAR (500) NULL,
    [wUserLineGrp] NVARCHAR (10)  NULL,
    [wStatus]      CHAR (1)       NULL,
    CONSTRAINT [PK_eSuggestTran] PRIMARY KEY CLUSTERED ([RowID] ASC)
);














GO
CREATE NONCLUSTERED INDEX [idx_eSuggestTran_Grp1]
    ON [dbo].[eSuggestTran]([wCompNo] ASC, [wCageCodeIn] ASC, [wLocation] ASC, [wAgentCodeIn] ASC);

