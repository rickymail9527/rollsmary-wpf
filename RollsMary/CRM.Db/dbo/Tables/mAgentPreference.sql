CREATE TABLE [dbo].[mAgentPreference] (
    [RowID]         BIGINT          NOT NULL,
    [wPreferenceCd] VARCHAR (50)    NOT NULL,
    [wValue]        NVARCHAR (1000) NOT NULL,
    [wStatus]       CHAR (1)        CONSTRAINT [DF_mAgentPreference_wStatus] DEFAULT ('A') NOT NULL,
    [wCrtDt]        DATETIME2 (7)   NOT NULL,
    [wCrtBy]        BIGINT          NOT NULL,
    [wUpdDt]        DATETIME2 (7)   NOT NULL,
    [wUpdBy]        BIGINT          NOT NULL,
    [wRefTable]     VARCHAR (50)    CONSTRAINT [DF_mAgentPreference_wRefTable] DEFAULT ('') NOT NULL,
    [wRefRid]       BIGINT          CONSTRAINT [DF_mAgentPreference_wRefRid] DEFAULT ((0)) NOT NULL,
    CONSTRAINT [PK_mAgentPreference] PRIMARY KEY CLUSTERED ([RowID] ASC)
);



