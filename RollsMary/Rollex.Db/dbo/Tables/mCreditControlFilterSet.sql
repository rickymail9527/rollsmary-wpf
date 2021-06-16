CREATE TABLE [dbo].[mCreditControlFilterSet] (
    [RowID]          BIGINT         IDENTITY (1, 1) NOT NULL,
    [wVersionNumber] INT            NOT NULL,
    [wFilterType]    VARCHAR (50)   NOT NULL,
    [wFilterGrp]     INT            NOT NULL,
    [wFilterSQLStr]  NVARCHAR (MAX) CONSTRAINT [DF_mCreditControlFilterSet_wOperator] DEFAULT ('') NOT NULL,
    [wDesc]          NVARCHAR (50)  CONSTRAINT [DF_mCreditControlFilterSet_wDesc] DEFAULT ('') NOT NULL,
    [wDesc_Eng]      VARCHAR (100)  CONSTRAINT [DF_mCreditControlFilterSet_wDesc1] DEFAULT ('') NOT NULL,
    CONSTRAINT [PK_mCreditControlFilterSet] PRIMARY KEY CLUSTERED ([RowID] ASC)
);

