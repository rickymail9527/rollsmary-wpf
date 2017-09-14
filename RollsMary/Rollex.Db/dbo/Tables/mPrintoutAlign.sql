CREATE TABLE [dbo].[mPrintoutAlign] (
    [RowID]           BIGINT        IDENTITY (1, 1) NOT NULL,
    [wCompGroupID]    VARCHAR (30)  NOT NULL,
    [wCompNo]         INT           NOT NULL,
    [wCageCodeIn]     VARCHAR (14)  CONSTRAINT [DF_mPrintoutAlign_wCageCodeIn] DEFAULT ('') NOT NULL,
    [wLineGrp]        NVARCHAR (10) NOT NULL,
    [wTableName]      VARCHAR (50)  NOT NULL,
    [wFieldName]      VARCHAR (50)  NOT NULL,
    [wLeft]           INT           NOT NULL,
    [wTop]            INT           NOT NULL,
    [wIsHeader]       CHAR (1)      CONSTRAINT [DF_mPrintoutAlign_wIsHeader] DEFAULT ('N') NULL,
    [wWidth]          INT           CONSTRAINT [DF_mPrintoutAlign_wWidth] DEFAULT ((0)) NULL,
    [wHeight]         INT           CONSTRAINT [DF_mPrintoutAlign_wHeight] DEFAULT ((0)) NULL,
    [wFontSize]       INT           CONSTRAINT [DF_mPrintoutAlign_wFontSize] DEFAULT ((0)) NULL,
    [wConverter]      VARCHAR (50)  NULL,
    [wConverterParam] VARCHAR (50)  NULL,
    [wStringFormat]   VARCHAR (20)  NULL,
    CONSTRAINT [mPrintoutAlign_pk] PRIMARY KEY CLUSTERED ([RowID] ASC) ON [PRIMARY]
);









