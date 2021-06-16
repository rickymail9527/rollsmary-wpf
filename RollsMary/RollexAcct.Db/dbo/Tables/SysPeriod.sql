CREATE TABLE [dbo].[SysPeriod] (
    [RowID]       INT          IDENTITY (1, 1) NOT NULL,
    [wPeriodCode] VARCHAR (20) NULL,
    [wDateStart]  DATETIME     NULL,
    [wDateEnd]    DATETIME     NULL,
    CONSTRAINT [PK_SysPeriod] PRIMARY KEY CLUSTERED ([RowID] ASC)
);

