CREATE TABLE [dbo].[eUnqualified] (
    [RowID]              BIGINT         NOT NULL,
    [wAgentCodeIn]       VARCHAR (14)   NOT NULL,
    [wDeptCd]            VARCHAR (30)   NOT NULL,
    [wCompNo]            INT            NOT NULL,
    [wUnqualifiedType]   VARCHAR (30)   NOT NULL,
    [wUnqualifiedStatus] VARCHAR (30)   NOT NULL,
    [wReason]            VARCHAR (30)   NOT NULL,
    [wDetails]           NVARCHAR (500) NOT NULL,
    [wFollowUpDetails]   NVARCHAR (500) NOT NULL,
    [wStatus]            CHAR (1)       NOT NULL,
    [wCrtDt]             DATETIME2 (7)  NOT NULL,
    [wCrtBy]             BIGINT         NOT NULL,
    [wUpdDt]             DATETIME2 (7)  NOT NULL,
    [wUpdBy]             BIGINT         NOT NULL,
    [wCounterRid]        BIGINT         CONSTRAINT [DF_eUnqualified_wCounterRid_1] DEFAULT ((0)) NOT NULL,
    [wBookingRid]        BIGINT         CONSTRAINT [DF_eUnqualified_wBookingRid] DEFAULT ((-1)) NOT NULL,
    CONSTRAINT [PK_eUnqualified] PRIMARY KEY CLUSTERED ([RowID] ASC)
);



