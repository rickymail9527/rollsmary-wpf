SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[BTM_GetAgentInfoByQR]
(
    -- exec apiGet.[GetAgentInfoByQR] '1000010180'

    @pAgentCodeIn BIGINT -- (必填)
)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT wAgentCodeIn = CASE WHEN wType = 'AGENT' THEN wAgentCodeIn ELSE wUpLvlAgentCodeIn END ,
		   wAgentCodeIn_Auth = CASE WHEN wType = 'AGENT' THEN '' ELSE wAgentCodeIn END ,
           wAgentCode,
           wType,
           wCName
    FROM dbo.mAgent
    WHERE wAgentCodeIn = @pAgentCodeIn;

END;


GO
