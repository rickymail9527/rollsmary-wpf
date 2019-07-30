CREATE TABLE [dbo].[zCopyAgent] (
    [wRid]            INT           IDENTITY (1, 1) NOT NULL,
    [wOldAgentCode]   NVARCHAR (20) NULL,
    [wOldAgentCodeIn] NVARCHAR (18) NULL,
    [wNewAgentCode]   NVARCHAR (20) NULL,
    [wNewAgentCodeIn] NVARCHAR (18) NULL,
    CONSTRAINT [PK_zCopyAgent] PRIMARY KEY CLUSTERED ([wRid] ASC) WITH (DATA_COMPRESSION = PAGE)
);





