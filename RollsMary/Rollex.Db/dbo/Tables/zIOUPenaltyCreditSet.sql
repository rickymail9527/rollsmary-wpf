CREATE TABLE [dbo].[zIOUPenaltyCreditSet] (
    [wRowID]          INT           IDENTITY (1, 1) NOT NULL,
    [wShareGrp]       NVARCHAR (20) NULL,
    [wShare]          NVARCHAR (20) NULL,
    [wShareDays]      INT           NULL,
    [wShareRate]      FLOAT (53)    NULL,
    [wDownLineDays]   INT           NULL,
    [wDownLineRate]   FLOAT (53)    NULL,
    [wShareGrpCodeIn] NVARCHAR (18) NULL,
    [wShareCodeIn]    NVARCHAR (18) NULL,
    [wType]           NVARCHAR (2)  NULL,
    [wYearMth]        NVARCHAR (6)  NULL,
    CONSTRAINT [PK_zIOUPenaltySet] PRIMARY KEY CLUSTERED ([wRowID] ASC) WITH (DATA_COMPRESSION = PAGE)
);





