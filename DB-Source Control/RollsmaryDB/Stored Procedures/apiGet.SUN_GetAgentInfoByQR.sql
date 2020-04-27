SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetAgentInfoByQR]
(
    -- exec apiGet.[GetAgentInfoByQR] '1000010180'

    @pAgentCodeIn BIGINT -- (必填)
)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT wAgentCodeIn = CASE WHEN wType = 'AGENT' THEN wAgentCodeIn ELSE wUpLvlAgentCodeIn END ,
           wAgentCode,
           wCName
    FROM dbo.mAgent
    WHERE wAgentCodeIn = @pAgentCodeIn;

END;


GO
