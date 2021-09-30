CREATE TABLE [dbo].[zIOURollAgentSet] (
    [wAgentCodeRollOrg]   NVARCHAR (18) NULL,
    [wAgentCodeInRollOrg] NVARCHAR (20) NULL,
    [wAgentCodeRollNew]   NVARCHAR (18) NULL,
    [wAgentCodeInRollNew] NVARCHAR (20) NULL,
    [wRefNo]              NVARCHAR (18) NULL,
    [wYearMth]            NVARCHAR (6)  NULL
)
WITH (DATA_COMPRESSION = PAGE);





