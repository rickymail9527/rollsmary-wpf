CREATE TABLE [dbo].[mAgentGroup] (
    [RowID]            BIGINT       IDENTITY (1, 1) NOT NULL,
    [wAgentCodeIn_Grp] VARCHAR (14) NULL,
    [wAgentCodeIn]     VARCHAR (14) NULL,
    CONSTRAINT [PK_mAgentGroup] PRIMARY KEY CLUSTERED ([RowID] ASC)
);






GO
