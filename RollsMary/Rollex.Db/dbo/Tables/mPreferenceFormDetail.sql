CREATE TABLE [dbo].[mPreferenceFormDetail] (
    [RowID]     BIGINT         IDENTITY (1, 1) NOT NULL,
    [wReferRid] BIGINT         NOT NULL,
    [wType]     VARCHAR (15)   NOT NULL,
    [wCode]     VARCHAR (15)   NULL,
    [wSeqNo]    SMALLINT       CONSTRAINT [DF__mPreferen__wSeqN__47FED732] DEFAULT ((0)) NULL,
    [wSelected] CHAR (1)       CONSTRAINT [DF__mPreferen__wSele__48F2FB6B] DEFAULT ('N') NULL,
    [wDesc]     NVARCHAR (500) NULL,
    [wUpdBy]    BIGINT         NULL,
    [wUpdDt]    DATETIME2 (7)  DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wTitle]    NVARCHAR (500) NULL,
    [wDescr]    NVARCHAR (500) NULL,
    CONSTRAINT [mPreferenceFormDetail_pk] PRIMARY KEY CLUSTERED ([RowID] ASC)
);







