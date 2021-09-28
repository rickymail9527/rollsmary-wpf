CREATE TABLE [dbo].[mCRMPickUpPlace] (
    [RowID]           BIGINT        NOT NULL,
    [wLineGrp]        NVARCHAR (10) NOT NULL,
    [wName]           NVARCHAR (30) NOT NULL,
    [wSearchKey]      NVARCHAR (20) NOT NULL,
    [wSortSeqNo]      INT           NOT NULL,
    [wShipTicket]     CHAR (1)      NOT NULL,
    [wAirTicket]      CHAR (1)      NOT NULL,
    [wFlightBoarding] CHAR (1)      NOT NULL,
    [wEntranceTicket] CHAR (1)      NOT NULL,
    [wStatus]         CHAR (1)      NOT NULL,
    [wUpdBy]          BIGINT        NOT NULL,
    [wUpdDt]          DATETIME2 (7) NOT NULL,
    CONSTRAINT [PK_mCRMPickUpPlace] PRIMARY KEY CLUSTERED ([RowID] ASC)
);






GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'A=使用中, S=已停用 ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMPickUpPlace', @level2type = N'COLUMN', @level2name = N'wStatus';




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'可否處理 - 門票', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMPickUpPlace', @level2type = N'COLUMN', @level2name = N'wEntranceTicket';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'可否處理 - 登機服務', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMPickUpPlace', @level2type = N'COLUMN', @level2name = N'wFlightBoarding';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'可否處理 - 機票', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMPickUpPlace', @level2type = N'COLUMN', @level2name = N'wAirTicket';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'可否處理 - 船票', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mCRMPickUpPlace', @level2type = N'COLUMN', @level2name = N'wShipTicket';

