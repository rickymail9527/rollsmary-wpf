CREATE TABLE [dbo].[zIOUDateCompare] (
    [wDate]                DATETIME      NULL,
    [wCurDateTime]         DATETIME      NULL,
    [wOrgDate]             DATETIME      NULL,
    [wTranType]            NVARCHAR (50) NULL,
    [wAgentCode]           NVARCHAR (50) NULL,
    [wRefNo]               NVARCHAR (50) NULL,
    [wAmount]              FLOAT (53)    CONSTRAINT [DF_ut_IOUCompare_wAmount] DEFAULT ((0)) NULL,
    [wDate_Correct]        DATETIME      NULL,
    [wShift_Correct]       NVARCHAR (5)  NULL,
    [wCurDateTime_Correct] DATETIME      NULL,
    [wOrgDate_Correct]     DATETIME      NULL
)
WITH (DATA_COMPRESSION = PAGE);





