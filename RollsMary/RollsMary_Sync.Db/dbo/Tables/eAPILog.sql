CREATE TABLE [dbo].[eAPILog] (
    [RowID]        BIGINT         NOT NULL,
    [wCurDateTime] DATETIME       NULL,
	[wQueueType]   VARCHAR (20)   NOT NULL DEFAULT (''),
    [wPriority]    INT			  NOT NULL  DEFAULT(5),
    [wApiName]     NVARCHAR (50)  CONSTRAINT [DF__eAPILog__wApiNam__05D8E0BE] DEFAULT ('') NULL,
    [wQueryStr]    NVARCHAR (MAX) CONSTRAINT [DF__eAPILog__wQueryS__06CD04F7] DEFAULT ('') NULL,
    [wPostData]    NVARCHAR (MAX) NULL,
    [wTranType]    VARCHAR (1)    CONSTRAINT [DF__eAPILog__wTranTy__07C12930] DEFAULT ('I') NOT NULL,
    [wSrc]         VARCHAR (10)   CONSTRAINT [DF__eAPILog__wSrc__08B54D69] DEFAULT ('UOCard') NOT NULL,
    [wResponse]    NVARCHAR (MAX) NULL,
    [wFailCnt]     INT            CONSTRAINT [DF__eAPILog__wFailCn__09A971A2] DEFAULT ((0)) NULL,
    [wReferRID]    BIGINT         NULL,
    [wStatus]      VARCHAR (1)    NULL,
    [wUpdDt]       DATETIME       NULL,
    [wActionDt]    DATETIME2 (7)  NULL,
    [wType]        VARCHAR (10)   CONSTRAINT [DF__eAPILog__wType__47DBAE45] DEFAULT ('') NULL,
    CONSTRAINT [eAPILog_pk] PRIMARY KEY CLUSTERED ([RowID] ASC)
);

