CREATE TABLE [dbo].[zWinLossRpt] (
    [wAgentCode]   NVARCHAR (18) NULL,
    [wAgentCodeIn] NVARCHAR (20) NULL,
    [wWinLoss]     FLOAT (53)    DEFAULT ((0)) NULL
)
WITH (DATA_COMPRESSION = PAGE);









