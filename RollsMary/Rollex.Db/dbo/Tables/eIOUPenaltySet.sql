CREATE TABLE [dbo].[eIOUPenaltySet] (
    [RowID]              BIGINT          NOT NULL,
    [wCompNo]            INT             NOT NULL,
    [wCageCodeIn]        VARCHAR (14)    NOT NULL,
    [wCurDateTime]       DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NOT NULL,
    [wAgentCodeIn_Group] VARCHAR (14)    NOT NULL,
    [wAgentCodeIn_Share] VARCHAR (14)    NULL,
    [wCreditDay_Share]   INT             CONSTRAINT [DF_eIOUPenaltySet_wCreditDay_Share] DEFAULT ((0)) NULL,
    [wPenaltyRate_Share] NUMERIC (18, 4) CONSTRAINT [DF_eIOUPenaltySet_wPenaltyRate_Share] DEFAULT ((0)) NULL,
    [wAgentCodeIn]       VARCHAR (14)    NULL,
    [wCreditDay]         INT             CONSTRAINT [DF_eIOUPenaltySet_wCreditDay_Down] DEFAULT ((0)) NULL,
    [wPenaltyRate]       NUMERIC (18, 4) CONSTRAINT [DF_eIOUPenaltySet_wPenaltyRate_Down] DEFAULT ((0)) NULL,
    [wType]              CHAR (1)        NOT NULL,
    [wStatus]            CHAR (1)        NOT NULL,
    [wRemark]            NVARCHAR (200)  NULL,
    [wUpdBy]             BIGINT          NULL,
    [wUpdDt]             DATETIME2 (7)   DEFAULT ([dbo].[fnUTC8Now]()) NULL,
    [wCurrCode]          VARCHAR (3)     CONSTRAINT [DF_eIOUPenaltySet_wCurrCode] DEFAULT ('') NOT NULL,
    [wRollSource]        VARCHAR (15)    CONSTRAINT [DF_eIOUPenaltySet_wRollSource] DEFAULT ('') NOT NULL,
    CONSTRAINT [PK__eIOUPenaltySet] PRIMARY KEY CLUSTERED ([RowID] ASC) WITH (DATA_COMPRESSION = PAGE) ON [PRIMARY]
);













