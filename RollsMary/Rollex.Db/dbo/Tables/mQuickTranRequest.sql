CREATE TABLE [dbo].[mQuickTranRequest] (
    [RowID]               BIGINT       NOT NULL,
    [wCustWinLossTranRID] BIGINT       NOT NULL,
    [wFromFollowBy]       BIGINT       NOT NULL,
    [wFromTableCodeIn]    VARCHAR (14) NOT NULL,
    [wFromSeatID]         INT          NOT NULL,
    [wToFollowBy]         BIGINT       NOT NULL,
    [wToTableCodeIn]      VARCHAR (14) NOT NULL,
    [wToSeatID]           INT          NOT NULL,
    [wAction]             VARCHAR (10) NULL,
    CONSTRAINT [PK__mQuickTr__FFEE74510E4DE823] PRIMARY KEY CLUSTERED ([RowID] ASC)
);

