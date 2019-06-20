CREATE TABLE [dbo].[eAPILogDoneVLine] (
    [wCurDateTime] DATETIME       NOT NULL,
	[wQueueType]   VARCHAR (20)   NOT NULL DEFAULT (''),
    [wPriority]    INT			  NOT NULL  DEFAULT(5),
    [wApiName]     NVARCHAR (50)  DEFAULT ('') NULL,
    [wQueryStr]    NVARCHAR (MAX) DEFAULT ('') NULL,
    [wPostData]    NVARCHAR (MAX) NULL,
    [wTranType]    VARCHAR (1)    DEFAULT ('I') NOT NULL,
    [wSrc]         VARCHAR (10)   DEFAULT ('UOCard') NOT NULL,
    [wResponse]    NVARCHAR (MAX) NULL,
    [wFailCnt]     INT            DEFAULT ((0)) NULL,
    [wReferRID]    BIGINT         NULL,
    [wStatus]      VARCHAR (1)    NULL,
    [wUpdDt]       DATETIME       NULL,
    [RowID]        BIGINT         IDENTITY (1, 1) NOT NULL,
    [wType]        VARCHAR (10)   DEFAULT ('') NULL,
    CONSTRAINT [PK_eAPILogDoneVLine] PRIMARY KEY NONCLUSTERED ([wCurDateTime] ASC, [RowID] ASC)
);

