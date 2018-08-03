CREATE TABLE [dbo].[mSettleCurrPrioritySet] (
    [wProcessName]        VARCHAR (50) NOT NULL,
    [wType]               VARCHAR (20) NOT NULL,
    [wLocationGrp_Source] VARCHAR (15) NOT NULL,
    [wLocationGrp_Target] VARCHAR (15) NOT NULL,
    [wCurrCode]           VARCHAR (3)  NOT NULL,
    [wPriority]           INT          NOT NULL,
    CONSTRAINT [PK_mSettleCurrPrioritySet] PRIMARY KEY CLUSTERED ([wProcessName] ASC, [wLocationGrp_Source] ASC, [wLocationGrp_Target] ASC, [wType] ASC, [wCurrCode] ASC)
);

