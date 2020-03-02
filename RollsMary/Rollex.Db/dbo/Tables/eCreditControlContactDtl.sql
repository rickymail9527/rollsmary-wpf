CREATE TABLE [dbo].[eCreditControlContactDtl] (
    [wContactRID] BIGINT        NOT NULL,
    [wSeqNo]      INT           DEFAULT ((1)) NOT NULL,
    [wLabel]      VARCHAR (20)  NOT NULL,
    [wRefNo]      VARCHAR (15)  DEFAULT ('') NOT NULL,
    [wCount]      INT           DEFAULT ((1)) NOT NULL,
    [wContCount]  INT           DEFAULT ((1)) NOT NULL,
    [wUpdBy]      BIGINT        NOT NULL,
    [wUpdDt]      DATETIME2 (7) DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    PRIMARY KEY CLUSTERED ([wContactRID] ASC, [wSeqNo] ASC, [wLabel] ASC)
);







