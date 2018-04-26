Select	
--UPDATE md
--SET md.wStatus = 'T'
'T' AS nwSysStage, md.wStatus, md.*
FROM dbo.mAgent md
INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = md.wUpLvlAgentCodeIn
INNER JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wAgentCodeIn
WHERE mae.wIsPatron = 'N' AND md.wType = 'AUTH' AND md.wAuthIdentity = 'MDBOSS'