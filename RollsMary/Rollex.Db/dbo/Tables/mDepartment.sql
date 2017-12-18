CREATE TABLE [dbo].[mDepartment] (
    [RowID]        BIGINT         IDENTITY (1, 1) NOT NULL,
    [wCode]        VARCHAR (30)   CONSTRAINT [DF__mDepartme__wCode__44985AA2] DEFAULT ('') NOT NULL,
    [wCName]       NVARCHAR (50)  CONSTRAINT [DF__mDepartme__wCNam__458C7EDB] DEFAULT ('') NOT NULL,
    [wEName]       NVARCHAR (100) CONSTRAINT [DF__mDepartme__wENam__4680A314] DEFAULT ('') NOT NULL,
    [wDescr]       NVARCHAR (500) CONSTRAINT [DF__mDepartme__wDesc__4774C74D] DEFAULT ('') NOT NULL,
    [wCreateDate]  DATETIME2 (7)  NOT NULL,
    [wActive]      CHAR (1)       CONSTRAINT [DF__mDepartment__wActive__550235E7] DEFAULT ('Y') NOT NULL,
    [wUpdBy]       BIGINT         NOT NULL,
    [wUpdDt]       DATETIME2 (7)  CONSTRAINT [DF__mDepartme__wUpdD__495D0FBF] DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wUserLineGrp] NVARCHAR (10)  CONSTRAINT [DF__mDepartme__wUser__4A5133F8] DEFAULT ('') NOT NULL,
    [wSeqNo]       SMALLINT       CONSTRAINT [DF__mDepartment__wSeqNo__540E11AE] DEFAULT ((0)) NOT NULL,
    CONSTRAINT [PK_mDepartment] PRIMARY KEY CLUSTERED ([wCode] ASC, [wActive] ASC, [wUserLineGrp] ASC)
);

