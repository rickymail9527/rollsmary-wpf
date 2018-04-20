CREATE TABLE [dbo].[GlVou] (
    [RowID]        BIGINT          IDENTITY (1, 1) NOT NULL,
    [wVouId]       INT             NOT NULL,
    [wVouPrefix]   VARCHAR (10)    NULL,
    [wVouYearMth]  VARCHAR (6)     NULL,
    [wVouNo]       VARCHAR (4)     NULL,
    [wVouDate]     DATETIME        NULL,
    [wRemark]      NVARCHAR (MAX)  NULL,
    [wVouImage]    VARBINARY (MAX) NULL,
    [wUpdBy]       BIGINT          NOT NULL,
    [wUpdDt]       DATETIME        NOT NULL,
    [wIsReviewed]  VARCHAR (1)     NULL,
    [wReviewUpdBy] BIGINT          NULL,
    [wLocationGrp] NVARCHAR (15)   NULL,
    CONSTRAINT [PK__GlVou__FFEE74510CBAE877] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (FILLFACTOR = 90)
);

