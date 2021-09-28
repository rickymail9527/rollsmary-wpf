CREATE TABLE [test].[tmpRollTran] (
    [wAgentCodeIn]     VARCHAR (10)  NOT NULL,
    [wAgentCode]       NVARCHAR (20) NULL,
    [wCardCode]        VARCHAR (5)   NULL,
    [wAgentCodeMain]   NVARCHAR (20) NULL,
    [wAgentCodeInMain] VARCHAR (10)  NULL,
    [wRollCnt]         INT           NULL,
    PRIMARY KEY CLUSTERED ([wAgentCodeIn] ASC)
);










GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'2013-1-7 15:20
Update eRollTran CardNo and wAgentCodeIn back to main account due to import problem
and then disable all useless agent ', @level0type = N'SCHEMA', @level0name = N'test', @level1type = N'TABLE', @level1name = N'tmpRollTran';

