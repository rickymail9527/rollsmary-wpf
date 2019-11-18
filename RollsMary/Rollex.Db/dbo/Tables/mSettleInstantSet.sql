CREATE TABLE [dbo].[mSettleInstantSet] (
    [RowID]           BIGINT         IDENTITY (1, 1) NOT NULL,
    [wCompNo]         INT            NULL,
    [wType]           VARCHAR (15)   NULL,
    [wItemCode]       VARCHAR (40)   NULL,
    [wDesc]           NVARCHAR (100) NULL,
    [wValue]          VARCHAR (500)  NULL,
    [wOption]         VARCHAR (500)  NULL,
    [wOptType]        VARCHAR (50)   NULL,
    [wLvlAgentCodeIn] VARCHAR (14)   NULL,
    [wIsEditByUser]   SMALLINT       NULL,
    [wOptValue]       VARCHAR (500)  NULL,
    [wSettleType]     VARCHAR (5)    CONSTRAINT [DF_mSettleInstantSet_wSettleType] DEFAULT ('') NULL,
    [wUpdBy]          BIGINT         NULL,
    [wUpdDt]          DATETIME2 (7)  CONSTRAINT [DF__mSettleIn__wUpdD__715DB21C] DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wOtherValue]     VARCHAR (500)  NULL,
    CONSTRAINT [mSettleInstantSet_pk] PRIMARY KEY CLUSTERED ([RowID] ASC)
);






















GO
