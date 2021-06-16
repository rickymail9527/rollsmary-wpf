CREATE TABLE [dbo].[mLevelSet] (
    [RowID]             INT           IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [wAgentLevel]       INT           NULL,
    [wCName]            NVARCHAR (50) NULL,
    [wEName]            NVARCHAR (50) NULL,
    [wRollUse]          SMALLINT      NULL,
    [wMarkerUse]        SMALLINT      NULL,
    [wStoreUse]         SMALLINT      NULL,
    [wExpenseUse]       SMALLINT      NULL,
    [wSettleItemSetUse] SMALLINT      NULL,
    [wHidden]           CHAR (1)      CONSTRAINT [DF_mLevelSet_wHidden] DEFAULT ('N') NULL,
    CONSTRAINT [PK_mLevelSet] PRIMARY KEY CLUSTERED ([RowID] ASC)
);





