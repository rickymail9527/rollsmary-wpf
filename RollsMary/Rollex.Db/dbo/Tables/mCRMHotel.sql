CREATE TABLE [dbo].[mCRMHotel] (
    [RowID]           BIGINT         NOT NULL,
    [wLineGrp]        NVARCHAR (10)  NOT NULL,
    [wCName]          NVARCHAR (100) NOT NULL,
    [wEName]          VARCHAR (100)  NOT NULL,
    [wJapanName]      NVARCHAR (100) NOT NULL,
    [wKoreaName]      NVARCHAR (100) NOT NULL,
    [wThaiName]       NVARCHAR (100) NOT NULL,
    [wCountryCode]    VARCHAR (3)    NOT NULL,
    [wIsExternal]     CHAR (1)       NOT NULL,
    [wParentHotelRID] BIGINT         NOT NULL,
    [wCurrCode]       VARCHAR (3)    NOT NULL,
    [wSearchKey]      NVARCHAR (20)  NOT NULL,
    [wAddress]        NVARCHAR (200) NOT NULL,
    [wRemark]         NVARCHAR (500) NOT NULL,
    [wSortSeqNo]      INT            NOT NULL,
    [wStatus]         CHAR (1)       NOT NULL,
    [wUpdBy]          BIGINT         CONSTRAINT [DF_mCRMHotel_wUpdBy] DEFAULT ('') NOT NULL,
    [wUpdDt]          DATETIME2 (7)  NOT NULL,
    CONSTRAINT [PK_mCRMHotel] PRIMARY KEY CLUSTERED ([RowID] ASC)
);






GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'A=使用中, S=已停用 ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMHotel', @level2type = N'COLUMN', @level2name = N'wStatus';




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'排序', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMHotel', @level2type = N'COLUMN', @level2name = N'wSortSeqNo';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'E=外管, I=內管酒店', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMHotel', @level2type = N'COLUMN', @level2name = N'wIsExternal';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Thailand Name', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMHotel', @level2type = N'COLUMN', @level2name = N'wThaiName';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Korea Name', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMHotel', @level2type = N'COLUMN', @level2name = N'wKoreaName';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Japanse Name', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMHotel', @level2type = N'COLUMN', @level2name = N'wJapanName';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Chinese Name (if相同名稱, Warming ONLY that can allow to pass)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMHotel', @level2type = N'COLUMN', @level2name = N'wCName';

