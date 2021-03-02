CREATE TABLE [dbo].[mCRMLookUp] (
    [RowID]        BIGINT         IDENTITY (1, 1) NOT NULL,
    [wType]        VARCHAR (15)   NOT NULL,
    [wCode]        VARCHAR (36)   NOT NULL,
    [wSeqNo]       SMALLINT       NOT NULL,
    [wTitle]       NVARCHAR (50)  NOT NULL,
    [wDescr]       NVARCHAR (500) NOT NULL,
    [wActive]      CHAR (1)       NOT NULL,
    [wUpdBy]       BIGINT         NOT NULL,
    [wUpdDt]       DATETIME2 (7)  NOT NULL,
    [wUserLineGrp] NVARCHAR (10)  NOT NULL,
    [wParentCode]  VARCHAR (15)   NOT NULL,
    [wCanEdit]     CHAR (1)       NOT NULL,
    [wCanSelect]   CHAR (1)       NOT NULL,
    CONSTRAINT [PK_mCRMLookUp] PRIMARY KEY CLUSTERED ([wType] ASC, [wCode] ASC, [wActive] ASC, [wUserLineGrp] ASC)
);



