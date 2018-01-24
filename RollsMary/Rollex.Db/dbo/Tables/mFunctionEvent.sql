CREATE TABLE [dbo].[mFunctionEvent] (
    [wFunctionCd] VARCHAR (40)  NOT NULL,
    [wActionType] VARCHAR (15)  NOT NULL,
    [wCheckField] VARCHAR (40)  NOT NULL,
    [wOperator]   CHAR (1)      NOT NULL,
    [wValue]      NVARCHAR (50) NOT NULL,
    [wEventType]  VARCHAR (10)  NOT NULL,
    [wStatus]     CHAR (1)      NOT NULL,
    CONSTRAINT [PK_mFunctionEvent] PRIMARY KEY CLUSTERED ([wFunctionCd] ASC, [wActionType] ASC, [wCheckField] ASC, [wValue] ASC, [wEventType] ASC)
);



