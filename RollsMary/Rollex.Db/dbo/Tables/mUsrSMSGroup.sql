CREATE TABLE [dbo].[mUsrSMSGroup] (
    [RowID]    BIGINT        IDENTITY (1, 1) NOT NULL,
    [wCompNo]  INT           DEFAULT ((0)) NOT NULL,
    [wSMSGrp]  VARCHAR (50)  NOT NULL,
    [wSMSType] VARCHAR (50)  NOT NULL,
    [wType]    VARCHAR (10)  NOT NULL,
    [wDesc]    NVARCHAR (50) NULL,
    [wSeq]     INT           NOT NULL,
    PRIMARY KEY CLUSTERED ([RowID] ASC)
);






GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'AGENT | MANAGE', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mUsrSMSGroup', @level2type = N'COLUMN', @level2name = N'wType';

