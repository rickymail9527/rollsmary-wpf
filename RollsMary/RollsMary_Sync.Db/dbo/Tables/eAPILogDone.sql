CREATE TABLE [dbo].[eAPILogDone] (
    [wCurDateTime] DATETIME       NOT NULL,
	[wQueueType]   VARCHAR (20)   NOT NULL DEFAULT (''),
    [wPriority]    INT			  NOT NULL  DEFAULT(5),
    [wApiName]     NVARCHAR (50)  CONSTRAINT [DF__eAPILogDo__wApiN__29572725] DEFAULT ('') NULL,
    [wQueryStr]    NVARCHAR (MAX) CONSTRAINT [DF__eAPILogDo__wQuer__2A4B4B5E] DEFAULT ('') NULL,
    [wPostData]    NVARCHAR (MAX) NULL,
    [wTranType]    VARCHAR (1)    CONSTRAINT [DF__eAPILogDo__wTran__2B3F6F97] DEFAULT ('I') NOT NULL,
    [wSrc]         VARCHAR (10)   CONSTRAINT [DF__eAPILogDon__wSrc__2C3393D0] DEFAULT ('UOCard') NOT NULL,
    [wResponse]    NVARCHAR (MAX) NULL,
    [wFailCnt]     INT            CONSTRAINT [DF__eAPILogDo__wFail__2D27B809] DEFAULT ((0)) NULL,
    [wReferRID]    BIGINT         NULL,
    [wStatus]      VARCHAR (1)    NULL,
    [wUpdDt]       DATETIME       NULL,
    [RowID]        BIGINT         IDENTITY (1, 1) NOT NULL,
    [wType]        VARCHAR (10)   CONSTRAINT [DF__eAPILogDo__wType__48CFD27E] DEFAULT ('') NULL,
    [wActionDt]    DATETIME2 (7)  NULL,
    CONSTRAINT [PK_eAPILogDone] PRIMARY KEY NONCLUSTERED ([RowID] ASC)
);

