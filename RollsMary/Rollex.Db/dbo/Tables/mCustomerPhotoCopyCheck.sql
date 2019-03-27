CREATE TABLE [dbo].[mCustomerPhotoCopyCheck] (
    [wCustomerRowID] BIGINT   NOT NULL,
    [wCopyed]        CHAR (1) NULL,
    CONSTRAINT [mCustomerPhotoCopyCheck_pk] PRIMARY KEY CLUSTERED ([wCustomerRowID] ASC)
);

