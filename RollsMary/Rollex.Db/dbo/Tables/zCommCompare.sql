CREATE TABLE [dbo].[zCommCompare] (
    [wAgentCode]     NVARCHAR (20) NULL,
    [wAgentCName]    NVARCHAR (30) NULL,
    [wTotComm]       FLOAT (53)    CONSTRAINT [DF_zCommCompare_wTotComm] DEFAULT ((0)) NULL,
    [wTotDrink]      FLOAT (53)    CONSTRAINT [DF_zCommCompare_wTotDrink] DEFAULT ((0)) NULL,
    [wBFDrink]       FLOAT (53)    CONSTRAINT [DF_zCommCompare_wBFDrink] DEFAULT ((0)) NULL,
    [wExp]           FLOAT (53)    CONSTRAINT [DF_zCommCompare_wExp] DEFAULT ((0)) NULL,
    [wDrinkRemain]   FLOAT (53)    CONSTRAINT [DF_zCommCompare_wDrinkRemain] DEFAULT ((0)) NULL,
    [wExpRemain]     FLOAT (53)    CONSTRAINT [DF_zCommCompare_wExpRemain] DEFAULT ((0)) NULL,
    [wBFExp]         FLOAT (53)    CONSTRAINT [DF_zCommCompare_wBFExp] DEFAULT ((0)) NULL,
    [wBFExpDeduct]   FLOAT (53)    CONSTRAINT [DF_zCommCompare_wBFExpDeduct] DEFAULT ((0)) NULL,
    [wPenalty]       FLOAT (53)    CONSTRAINT [DF_zCommCompare_wPenalty] DEFAULT ((0)) NULL,
    [wPenaltyDeduct] FLOAT (53)    CONSTRAINT [DF_zCommCompare_wPenaltyDeduct] DEFAULT ((0)) NULL,
    [wComm]          FLOAT (53)    CONSTRAINT [DF_zCommCompare_wComm] DEFAULT ((0)) NULL,
    [wType]          NVARCHAR (10) NULL,
    [wDiff1]         SMALLINT      NULL,
    [wDiff2]         SMALLINT      NULL
)
WITH (DATA_COMPRESSION = PAGE);





