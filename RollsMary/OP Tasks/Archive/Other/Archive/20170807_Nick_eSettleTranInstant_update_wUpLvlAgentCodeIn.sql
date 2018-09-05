DECLARE @sContext_info VARBINARY(128);
SET @sContext_info = CAST('skipTableLog' AS VARBINARY(128));
SET CONTEXT_INFO @sContext_info;

SELECT esti.* , ma.wUpLvlAgentCodeIn
--UPDATE esti SET esti.wUpLvlAgentCodeIn = ma.wUpLvlAgentCodeIn
FROM dbo.eSettleTranInstant esti
INNER JOIN dbo.mAgent ma
	ON ma.wAgentCodeIn = esti.wAgentCodeIn