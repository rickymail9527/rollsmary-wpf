CREATE TABLE [test].[TestCase] (
    [wRowId]                INT           IDENTITY (1, 1) NOT NULL,
    [wShareDate]            DATETIME      NULL,
    [wYearMth]              NVARCHAR (6)  NULL,
    [wShowBaseLevel]        NVARCHAR (1)  NULL,
    [wBaseOnShareLevel]     NVARCHAR (1)  NULL,
    [wFilterAgentCodeIn]    NVARCHAR (18) NULL,
    [wFilterLvlAgentCodeIn] NVARCHAR (18) NULL,
    [wRequestLevel]         INT           NULL,
    [wIsSHRMode]            VARCHAR (1)   NULL,
    CONSTRAINT [PK_TestCase] PRIMARY KEY CLUSTERED ([wRowId] ASC)
);

