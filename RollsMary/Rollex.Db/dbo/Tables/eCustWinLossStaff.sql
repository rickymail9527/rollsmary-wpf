CREATE TABLE [dbo].[eCustWinLossStaff] (
    [RowID]               BIGINT         NOT NULL,
    [wCustWinLossTranRID] BIGINT         NULL,
    [wOperateTranDtlRID]  BIGINT         NULL,
    [wFollowBy]           BIGINT         NOT NULL,
    [wStartDt]            DATETIME2 (7)  CONSTRAINT [DF__eCustWinL__wStar__7B49710E] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wEndDt]              DATETIME2 (7)  NULL,
    [wStatus]             CHAR (1)       CONSTRAINT [DF__eCustWinL__wStat__7C3D9547] DEFAULT ('O') NOT NULL,
    [wUpdDt]              DATETIME2 (7)  CONSTRAINT [DF__eCustWinL__wUpdD__7D31B980] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wAuthBy]             BIGINT         NULL,
    [wRemark]             NVARCHAR (500) NULL,
    CONSTRAINT [PK__eCustWin__FFEE7451A32D5EE7] PRIMARY KEY CLUSTERED ([RowID] ASC)
);










GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'''P'' = pending, ''E'' = Cut Shift pending, ''O'' = Open, ''S'' = Shift Open, ''C'' = Close, ''D'' = Delete', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eCustWinLossStaff', @level2type = N'COLUMN', @level2name = N'wStatus';

