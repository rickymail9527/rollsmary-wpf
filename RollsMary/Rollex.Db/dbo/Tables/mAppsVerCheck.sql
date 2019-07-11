CREATE TABLE [dbo].[mAppsVerCheck] (
    [wSeqID]        INT          IDENTITY (1, 1) NOT NULL,
    [wVersion]      VARCHAR (50) NOT NULL,
    [wUpdateNeeded] CHAR (1)     NOT NULL,
    [wAppsID]       VARCHAR (50) NOT NULL,
    CONSTRAINT [mAppsVerCheck_pk] PRIMARY KEY CLUSTERED ([wSeqID] ASC)
);

