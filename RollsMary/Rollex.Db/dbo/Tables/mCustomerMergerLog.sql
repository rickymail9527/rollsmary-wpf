CREATE TABLE [dbo].[mCustomerMergerLog] (
    [RowID]              BIGINT        IDENTITY (1, 1) NOT NULL,
    [wTableName]         NVARCHAR (50) NULL,
    [wTableRowID]        BIGINT        NULL,
    [wCurrentCustomerID] BIGINT        NULL,
    [wUpdateCustomerID]  BIGINT        NULL,
    [wUpdBy]             BIGINT        NULL,
    [wUpdDt]             DATETIME2 (7) DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    CONSTRAINT [mCustomerMergerLog_pk] PRIMARY KEY CLUSTERED ([RowID] ASC)
);







