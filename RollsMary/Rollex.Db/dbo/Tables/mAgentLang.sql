CREATE TABLE [dbo].[mAgentLang] (
    [RowID]       BIGINT        NOT NULL,
    [wCompNo]     INT           CONSTRAINT [DF__mAgentLan__wComp__17036CC0] DEFAULT ((0)) NOT NULL,
    [wCageCodeIn] VARCHAR (14)  CONSTRAINT [DF__mAgentLan__wCage__17F790F9] DEFAULT ('') NOT NULL,
    [wLangCode]   VARCHAR (50)  CONSTRAINT [DF__mAgentLan__wLang__18EBB532] DEFAULT ('') NOT NULL,
    [wCName]      NVARCHAR (20) CONSTRAINT [DF__mAgentLan__wCNam__19DFD96B] DEFAULT ('') NOT NULL,
    [wEName]      NVARCHAR (20) CONSTRAINT [DF__mAgentLan__wENam__1AD3FDA4] DEFAULT ('') NOT NULL,
    [wUpdBy]      BIGINT        NULL,
    [wUpdDt]      DATETIME2 (7) DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    CONSTRAINT [PK__mAgentLang__160F4887] PRIMARY KEY CLUSTERED ([RowID] ASC)
);












GO
