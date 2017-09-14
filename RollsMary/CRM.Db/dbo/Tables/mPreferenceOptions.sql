CREATE TABLE [dbo].[mPreferenceOptions] (
    [RowID]           BIGINT         NOT NULL,
    [wPreferenceCd]   VARCHAR (50)   NOT NULL,
    [wParentCd]       VARCHAR (50)   NOT NULL,
    [wIsTextInput]    CHAR (1)       NOT NULL,
    [wAcceptMultiple] CHAR (1)       NOT NULL,
    [wIsOthers]       CHAR (1)       NOT NULL,
    [wCName]          NVARCHAR (100) NOT NULL,
    [wEName]          VARCHAR (100)  NOT NULL,
    [wSeqNo]          INT            CONSTRAINT [DF_mPreferenceOptions_wSeqNo] DEFAULT ((0)) NOT NULL,
    [wStatus]         CHAR (1)       CONSTRAINT [DF_mPreferenceOptions_wStatus] DEFAULT ('A') NOT NULL,
    [wCrtDt]          DATETIME2 (7)  NOT NULL,
    [wCrtBy]          BIGINT         NOT NULL,
    [wUpdDt]          DATETIME2 (7)  NOT NULL,
    [wUpdBy]          BIGINT         NOT NULL,
    CONSTRAINT [PK_mPreferenceOptions] PRIMARY KEY CLUSTERED ([RowID] ASC)
);

