CREATE TABLE [dbo].[mTelebetComp] (
    [RowID]               BIGINT        IDENTITY (1, 1) NOT NULL,
    [wType]               VARCHAR (20)  NOT NULL,
    [wStatus]             CHAR (1)      NOT NULL,
    [wAgentCodeIn]        VARCHAR (14)  NOT NULL,
    [wCompanyCode]        VARCHAR (20)  NOT NULL,
    [wCompanyName]        NVARCHAR (40) NOT NULL,
    [wCompCurrCode]       VARCHAR (3)   NOT NULL,
    [wCompTel]            VARCHAR (50)  NULL,
    [wIsUnlimit]          CHAR (1)      CONSTRAINT [DF_mTelebetComp_wIsUnlimit] DEFAULT ('N') NOT NULL,
    [wGameOpUserIdPreFix] VARCHAR (10)  CONSTRAINT [DF_mTelebetComp_wGameOpUserIdPreFix] DEFAULT ('') NOT NULL,
    CONSTRAINT [PK_mTelebetComp] PRIMARY KEY CLUSTERED ([RowID] ASC)
);







