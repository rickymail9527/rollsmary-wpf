CREATE TABLE [dbo].[zAgentTreeCorrect] (
    [wAgentCode01] NVARCHAR (20) CONSTRAINT [DF_eAgentLevelCorrect_wAgentCode01] DEFAULT ('') NULL,
    [wAgentCode02] NVARCHAR (20) CONSTRAINT [DF_eAgentLevelCorrect_wAgentCode02] DEFAULT ('') NULL,
    [wAgentCode03] NVARCHAR (20) CONSTRAINT [DF_eAgentLevelCorrect_wAgentCode03] DEFAULT ('') NULL,
    [wAgentCode04] NVARCHAR (20) CONSTRAINT [DF_eAgentLevelCorrect_wAgentCode04] DEFAULT ('') NULL,
    [wAgentCode05] NVARCHAR (20) CONSTRAINT [DF_eAgentLevelCorrect_wAgentCode05] DEFAULT ('') NULL,
    [wAgentCode06] NVARCHAR (20) CONSTRAINT [DF_eAgentLevelCorrect_wAgentCode06] DEFAULT ('') NULL,
    [wAgentCode07] NVARCHAR (20) CONSTRAINT [DF_eAgentLevelCorrect_wAgentCode07] DEFAULT ('') NULL,
    [wAgentCode08] NVARCHAR (20) CONSTRAINT [DF_eAgentLevelCorrect_wAgentCode08] DEFAULT ('') NULL,
    [wAgentCode09] NVARCHAR (20) CONSTRAINT [DF_eAgentLevelCorrect_wAgentCode09] DEFAULT ('') NULL,
    [wRowID]       INT           IDENTITY (1, 1) NOT NULL,
    [wStatus]      NVARCHAR (2)  CONSTRAINT [DF_eAgentLevelCorrect_wStatus] DEFAULT ('O') NULL,
    CONSTRAINT [PK_eAgentLevelCorrect] PRIMARY KEY CLUSTERED ([wRowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);





