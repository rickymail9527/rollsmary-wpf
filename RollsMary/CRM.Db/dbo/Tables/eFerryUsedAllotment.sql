CREATE TABLE [dbo].[eFerryUsedAllotment] (
    [RowID]       BIGINT          NOT NULL,
    [wSvCtrCd]    BIGINT          NOT NULL,
    [wTicketNo]   BIGINT          NOT NULL,
    [wValidDate]  DATE            NOT NULL,
    [wTicketType] VARCHAR (5)     NOT NULL,
    [wRouteID]    BIGINT          NOT NULL,
    [wClassCd]    NCHAR (10)      NOT NULL,
    [wAmt]        NUMERIC (18, 2) NOT NULL,
    [wStatus]     VARCHAR (5)     NOT NULL,
    [wSeqNo]      NCHAR (10)      NOT NULL,
    [wCrtDt]      DATETIME2 (7)   NOT NULL,
    [wCrtBy]      BIGINT          NOT NULL,
    [wUpdDt]      DATETIME2 (7)   NOT NULL,
    [wUpdBy]      BIGINT          NOT NULL,
    CONSTRAINT [PK_eFerryUsedAllotment] PRIMARY KEY CLUSTERED ([RowID] ASC)
);




GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Voucher/Tickets Status ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eFerryUsedAllotment', @level2type = N'COLUMN', @level2name = N'wStatus';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'refer to mRoute.ID', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eFerryUsedAllotment', @level2type = N'COLUMN', @level2name = N'wRouteID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'LookUp Table, (refer to FERRY_CLASS)', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'eFerryUsedAllotment', @level2type = N'COLUMN', @level2name = N'wClassCd';

