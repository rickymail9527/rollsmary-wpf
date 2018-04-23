CREATE TABLE [dbo].[mExpense] (
    [RowID]          BIGINT          NOT NULL,
    [wCompNo]        INT             NOT NULL,
    [wCageCodeIn]    VARCHAR (14)    NOT NULL,
    [wExpTypeCode]   VARCHAR (30)    NULL,
    [wExpTargetCode] VARCHAR (30)    NULL,
    [wExpCode]       VARCHAR (30)    NULL,
    [wExpSubCode1]   VARCHAR (30)    NULL,
    [wExpParentCode] VARCHAR (30)    NULL,
    [wCName]         NVARCHAR (30)   NULL,
    [wEName]         NVARCHAR (30)   NULL,
    [wPrice]         NUMERIC (18, 4) CONSTRAINT [DF_mExpense_wPrice] DEFAULT ((0)) NULL,
    [wDeductType]    CHAR (2)        NULL,
    [wStatus]        CHAR (1)        NULL,
    [wTerminateDate] DATE            NULL,
    [wUpdBy]         BIGINT          NULL,
    [wUpdDt]         DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wSortNo]        INT             NULL,
    [wPrtGrp]        VARCHAR (5)     NULL,
    [wLevel]         INT             NULL,
    [wType]          VARCHAR (20)    NULL,
    [wCurrCode]      VARCHAR (3)     NULL,
    [wFxRate]        NUMERIC (12, 6) NULL,
    CONSTRAINT [PK__mExpense__5AEE82B9] PRIMARY KEY CLUSTERED ([RowID] ASC)
);














GO



GO



GO
CREATE NONCLUSTERED INDEX [PK_mExpense03]
    ON [dbo].[mExpense]([wCompNo] ASC, [wExpCode] ASC, [wType] ASC);


GO
CREATE NONCLUSTERED INDEX [PI_eExpTran05_EP]
    ON [dbo].[mExpense]([wType] ASC)
    INCLUDE([wCName], [wCompNo], [wExpTypeCode]);


GO
CREATE NONCLUSTERED INDEX [NonClusteredIndex-20140730-082604]
    ON [dbo].[mExpense]([wType] ASC, [wCompNo] ASC, [wExpCode] ASC);

