CREATE TABLE [dbo].[mLookUp] (
    [RowID]        BIGINT         IDENTITY (1, 1) NOT NULL,
    [wType]        VARCHAR (15)   NOT NULL,
    [wCode]        VARCHAR (30)   DEFAULT ('') NOT NULL,
    [wSeqNo]       SMALLINT       CONSTRAINT [DF__mLookUp__wSeqNo__540E11AE] DEFAULT ((0)) NULL,
    [wTitle]       NVARCHAR (50)  NULL,
    [wDescr]       NVARCHAR (500) NULL,
    [wActive]      CHAR (1)       CONSTRAINT [DF__mLookUp__wActive__550235E7] DEFAULT ('Y') NOT NULL,
    [wUpdBy]       BIGINT         NOT NULL,
    [wUpdDt]       DATETIME2 (7)  DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wUserLineGrp] NVARCHAR (10)  DEFAULT ('GLOBAL') NOT NULL,
    [wParentCode]  VARCHAR (15)   NULL,
    [wCanEdit]     CHAR (1)       DEFAULT ('N') NOT NULL,
    [wCanSelect]   CHAR (1)       DEFAULT ('Y') NOT NULL,
    CONSTRAINT [PK_mLookUp] PRIMARY KEY CLUSTERED ([wType] ASC, [wCode] ASC, [wActive] ASC, [wUserLineGrp] ASC)
);


























GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'N = User can''t select, Sys fill.
Y = Normal.', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mLookUp', @level2type = N'COLUMN', @level2name = N'wCanSelect';


GO
EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'N = Sys
Y = Usr', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'mLookUp', @level2type = N'COLUMN', @level2name = N'wCanEdit';


GO



GO
CREATE NONCLUSTERED INDEX [PI_mLookUp01]
    ON [dbo].[mLookUp]([wType] ASC, [wActive] ASC);


GO
